// Listens for a few words or phrases, offline, with Vosk (Apache 2.0, see vosk/LICENSE.txt).
// Same rules as WordListener.cs: the game sends 16 kHz, 16-bit, mono sound on standard input. It
// opens no microphone, writes no files, uses no network and keeps nothing it hears.
// It answers "ready", then "word hello pip 0.91". It stops when the game closes the pipe.
// Build: csc /platform:x64 /target:winexe /out:vosk\VoskListener.exe VoskListener.cs
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;

class VoskListener
{
    const string Dll = "libvosk";
    [DllImport(Dll, CallingConvention = CallingConvention.Cdecl)] static extern void vosk_set_log_level(int level);
    [DllImport(Dll, CallingConvention = CallingConvention.Cdecl)] static extern IntPtr vosk_model_new(string path);
    [DllImport(Dll, CallingConvention = CallingConvention.Cdecl)] static extern int vosk_model_find_word(IntPtr model, string word);
    [DllImport(Dll, CallingConvention = CallingConvention.Cdecl)] static extern IntPtr vosk_recognizer_new_grm(IntPtr model, float rate, string grammar);
    [DllImport(Dll, CallingConvention = CallingConvention.Cdecl)] static extern void vosk_recognizer_set_words(IntPtr r, int on);
    [DllImport(Dll, CallingConvention = CallingConvention.Cdecl)] static extern int vosk_recognizer_accept_waveform(IntPtr r, byte[] data, int length);
    [DllImport(Dll, CallingConvention = CallingConvention.Cdecl)] static extern IntPtr vosk_recognizer_result(IntPtr r);
    [DllImport(Dll, CallingConvention = CallingConvention.Cdecl)] static extern IntPtr vosk_recognizer_partial_result(IntPtr r);
    [DllImport(Dll, CallingConvention = CallingConvention.Cdecl)] static extern IntPtr vosk_recognizer_final_result(IntPtr r);

    // If the game has closed the pipe there is nobody to answer, so stop at once.
    static void Say(string s) { try { Console.Out.WriteLine(s); Console.Out.Flush(); } catch (IOException) { Environment.Exit(0); } }
    static string Text(IntPtr p) { return Marshal.PtrToStringAnsi(p) ?? ""; }

    static int Main(string[] args)
    {
        var wanted = new List<string>(); var others = new List<string>(); bool not = false;
        foreach (string a in args) { if (a == "--not") not = true; else (not ? others : wanted).Add(a.ToLowerInvariant()); }
        try
        {
            // A relative path, so a folder name with unusual letters does no harm.
            Environment.CurrentDirectory = AppDomain.CurrentDomain.BaseDirectory;
            vosk_set_log_level(-1);
            IntPtr model = vosk_model_new("model");
            if (model == IntPtr.Zero) { Say("error no-model"); return 2; }
            var all = new List<string>();
            foreach (string w in wanted)
            {
                foreach (string part in w.Split(' ')) if (vosk_model_find_word(model, part) < 0) Say("unknown " + part);
                all.Add(w);
                // People pause inside a phrase ("Hello... Pip!"), so its words count one by one too.
                if (w.Contains(" ")) all.AddRange(w.Split(' '));
            }
            all.AddRange(others); all.Add("[unk]");
            string grammar = "[\"" + string.Join("\",\"", all.ToArray()) + "\"]";
            IntPtr r = vosk_recognizer_new_grm(model, 16000f, grammar);
            if (r == IntPtr.Zero) { Say("error grammar"); return 3; }
            vosk_recognizer_set_words(r, 1);
            Say("ready");
            Stream input = Console.OpenStandardInput();
            var buffer = new byte[3200]; int have = 0; string last = ""; int same = 0;
            while (true)
            {
                int n = input.Read(buffer, have, buffer.Length - have);
                if (n <= 0) break;
                have += n;
                if (have < buffer.Length) continue;     // a tenth of a second
                have = 0;
                if (vosk_recognizer_accept_waveform(r, buffer, buffer.Length) != 0) { Report(Text(vosk_recognizer_result(r)), wanted); last = ""; same = 0; continue; }
                // Answer as soon as a wanted phrase has stood still for a moment, not after a long silence.
                Match p = Regex.Match(Text(vosk_recognizer_partial_result(r)), "\"partial\"\\s*:\\s*\"([^\"]*)\"");
                string now = p.Success ? p.Groups[1].Value : "";
                same = now == last ? same + 1 : 0; last = now;
                if (same >= 2 && now != "" && wanted.Exists(w => (" " + now).EndsWith(" " + w))) { Report(Text(vosk_recognizer_final_result(r)), wanted); last = ""; same = 0; }
            }
            return 0;
        }
        catch (Exception e) { Say("error " + e.GetType().Name); return 1; }
    }

    static void Report(string json, List<string> wanted)
    {
        var words = new List<string>(); var sure = new List<double>();
        foreach (Match m in Regex.Matches(json, "\"conf\"\\s*:\\s*([0-9.]+)[^}]*?\"word\"\\s*:\\s*\"([^\"]*)\""))
        { sure.Add(double.Parse(m.Groups[1].Value, CultureInfo.InvariantCulture)); words.Add(m.Groups[2].Value); }
        foreach (string w in wanted)
        {
            string[] part = w.Split(' ');
            for (int i = 0; i + part.Length <= words.Count; i++)
            {
                double worst = 1; bool hit = true;
                for (int k = 0; k < part.Length; k++) { if (words[i + k] != part[k]) { hit = false; break; } worst = Math.Min(worst, sure[i + k]); }
                if (hit) { Say("word " + w + " " + worst.ToString("0.00", CultureInfo.InvariantCulture)); break; }
            }
        }
    }
}
