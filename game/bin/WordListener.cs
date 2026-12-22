// Listens for a few words, offline, using the speech recogniser built into Windows.
// The game sends it sound (16 kHz, 16-bit, mono) on standard input. It opens no microphone, writes
// no files and uses no network. It answers on standard output: "ready", then "word marco 0.91".
// It stops when the game closes the pipe.
// Build: csc /target:winexe /reference:System.Speech.dll /out:WordListener.exe WordListener.cs
using System;
using System.Collections.Generic;
using System.IO;
using System.Speech.AudioFormat;
using System.Speech.Recognition;
using System.Threading;

class Pipe : Stream
{
    readonly Stream source;
    public readonly ManualResetEvent Ended = new ManualResetEvent(false);
    public Pipe(Stream s) { source = s; }
    public override int Read(byte[] buffer, int offset, int count)
    {
        int got = 0;  // the recogniser treats a short read as the end, so always fill the request
        while (got < count)
        {
            int n = source.Read(buffer, offset + got, count - got);
            if (n <= 0) { Ended.Set(); break; }
            got += n;
        }
        return got;
    }
    public override bool CanRead { get { return true; } }
    public override bool CanSeek { get { return false; } }
    public override bool CanWrite { get { return false; } }
    public override long Length { get { return -1; } }
    public override long Position { get { return 0; } set { } }
    public override long Seek(long o, SeekOrigin s) { return 0; }
    public override void SetLength(long v) { }
    public override void Write(byte[] b, int o, int c) { }
    public override void Flush() { }
}

class WordListener
{
    // If the game has closed the pipe there is nobody to answer, so stop at once.
    static void Say(string s) { try { Console.Out.WriteLine(s); Console.Out.Flush(); } catch (IOException) { Environment.Exit(0); } }

    static int Main(string[] args)
    {
        // Arguments: the words to report, then "--not" and similar words that must not count.
        var wanted = new List<string>(); var others = new List<string>(); bool not = false;
        foreach (string a in args) { if (a == "--not") not = true; else (not ? others : wanted).Add(a.ToLowerInvariant()); }
        try
        {
            RecognizerInfo pick = null;
            foreach (RecognizerInfo r in SpeechRecognitionEngine.InstalledRecognizers())
                if (r.Culture.TwoLetterISOLanguageName == "en") { pick = r; break; }
            if (pick == null) { Say("error no-english"); return 2; }
            var engine = new SpeechRecognitionEngine(pick);
            // Never learn from the player's voice.
            foreach (string s in new[] { "AdaptationOn", "PersistedBackgroundAdaptation" })
                try { engine.UpdateRecognizerSetting(s, 0); } catch { }
            var all = new Choices(); all.Add(wanted.ToArray()); if (others.Count > 0) all.Add(others.ToArray());
            var b = new GrammarBuilder(all); b.Culture = pick.Culture;
            engine.LoadGrammar(new Grammar(b));
            engine.EndSilenceTimeout = TimeSpan.FromMilliseconds(150);
            engine.EndSilenceTimeoutAmbiguous = TimeSpan.FromMilliseconds(250);
            engine.SpeechRecognized += (o, e) => {
                if (wanted.Contains(e.Result.Text))
                    Say("word " + e.Result.Text + " " + e.Result.Confidence.ToString("0.00", System.Globalization.CultureInfo.InvariantCulture));
            };
            var pipe = new Pipe(Console.OpenStandardInput());
            engine.SetInputToAudioStream(pipe, new SpeechAudioFormatInfo(16000, AudioBitsPerSample.Sixteen, AudioChannel.Mono));
            var done = new ManualResetEvent(false);
            engine.RecognizeCompleted += (o, e) => done.Set();
            engine.RecognizeAsync(RecognizeMode.Multiple);
            Say("ready");
            pipe.Ended.WaitOne();
            done.WaitOne(1500); Environment.Exit(0);
            return 0;
        }
        catch (Exception e) { Say("error " + e.GetType().Name); return 1; }
    }
}
