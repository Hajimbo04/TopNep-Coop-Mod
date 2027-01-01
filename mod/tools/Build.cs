// Headless patcher built on UndertaleModLib (compiled and started by build.ps1).
// Args: <clean data.win> <mod folder> <output data.win> <log file>
// mod\src\<code entry>.gml      = our own code (replaces or creates that entry)
// mod\patches\<code entry>.patch = blocks ending in @@END:
//     @@FIND ... @@REPLACE ...     (text must occur exactly once)
//     @@FINDALL ... @@REPLACE ...  (every occurrence)
//     @@APPEND ...                 (added at the end)
// mod\objects.txt               = new objects (name parent sprite)
// mod\mirror.txt                = "A => B": collision events against A also fire against B
// mod\rename.txt                = "old => new" text replaced in every game script,
//                                 or only in some: "old => new @ name,name"
// {{VERSION}} in either is replaced with the text of mod\VERSION.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using UndertaleModLib;
using UndertaleModLib.Compiler;
using UndertaleModLib.Models;

class Build
{
    static int Main(string[] args)
    {
        var log = new StringBuilder();
        int ok = 0, failed = 0;
        try
        {
            string input = args[0], mod = args[1], output = args[2];
            string version = File.ReadAllText(Path.Combine(mod, "VERSION")).Trim();
            UndertaleData data;
            using (var f = File.OpenRead(input)) data = UndertaleIO.Read(f);

            var group = new CodeImportGroup(data) { ThrowOnNoOpFindReplace = true };

            foreach (string line in Lines(mod, "objects.txt"))
            {
                string[] part = line.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                var parent = data.GameObjects.ByName(part[1]);
                var sprite = data.Sprites.ByName(part[2]);
                if (parent == null || sprite == null || data.GameObjects.ByName(part[0]) != null)
                    throw new Exception("bad object line: " + line);
                data.GameObjects.Add(new UndertaleGameObject
                {
                    Name = data.Strings.MakeString(part[0]), ParentId = parent, Sprite = sprite, Visible = true
                });
                log.AppendLine("OK    object  " + part[0]); ok++;
            }

            var sources = new Dictionary<string, string>();

            foreach (string file in Files(mod, "src", "*.gml"))
            {
                string name = Path.GetFileNameWithoutExtension(file);
                try
                {
                    group.QueueReplace(name, Text(file, version));
                    log.AppendLine("OK    src     " + name); ok++;
                }
                catch (Exception e) { log.AppendLine("FAIL  src     " + name + " :: " + e.Message); failed++; }
            }

            foreach (string file in Files(mod, "patches", "*.patch"))
            {
                string name = Path.GetFileNameWithoutExtension(file);
                try
                {
                    var code = data.Code.ByName(name);
                    if (code == null) throw new Exception("code entry not found");
                    string source = Norm(new Underanalyzer.Decompiler.DecompileContext(
                        group.GlobalContext, code, data.ToolInfo.DecompilerSettings).DecompileToString());
                    sources[name] = Apply(source, Text(file, version));
                    log.AppendLine("OK    patch   " + name); ok++;
                }
                catch (Exception e) { log.AppendLine("FAIL  patch   " + name + " :: " + e.Message); failed++; }
            }

            foreach (string line in Lines(mod, "rename.txt"))
            {
                string[] part = line.Split(new[] { " => " }, StringSplitOptions.None);
                int hits = 0;
                string[] only = null;
                int at = part[1].IndexOf(" @ ", StringComparison.Ordinal);
                if (at >= 0)
                {
                    only = part[1].Substring(at + 3).Split(',');
                    part[1] = part[1].Substring(0, at);
                }
                var missing = only == null ? new List<string>() : only.ToList();
                foreach (var code in data.Code.Where(c => c.ParentEntry == null).ToList())
                {
                    string name = code.Name.Content, source;
                    if (!sources.TryGetValue(name, out source))
                        source = Norm(new Underanalyzer.Decompiler.DecompileContext(
                            group.GlobalContext, code, data.ToolInfo.DecompilerSettings).DecompileToString());
                    if ((only != null && !only.Contains(name)) || !source.Contains(part[0])) continue;
                    missing.Remove(name);
                    sources[name] = source.Replace(part[0], part[1]);
                    hits++;
                }
                if (hits > 0 && missing.Count == 0) { log.AppendLine("OK    rename  " + part[0] + " in " + hits + " scripts"); ok++; }
                else { log.AppendLine("FAIL  rename  " + part[0] + " :: not found " + string.Join(",", missing)); failed++; }
            }

            foreach (var pair in sources) group.QueueReplace(pair.Key, pair.Value);

            if (failed == 0)
            {
                CompileResult result = group.Import(false);
                if (!result.Successful)
                {
                    log.AppendLine("COMPILE FAILED");
                    log.AppendLine(result.PrintAllErrors(false));
                    failed++;
                }
                else
                {
                    foreach (string line in Lines(mod, "mirror.txt"))
                    {
                        int count = Mirror(data, line.Split(new[] { " => " }, StringSplitOptions.None));
                        if (count > 0) { log.AppendLine("OK    mirror  " + line + ": " + count + " collision events"); ok++; }
                        else { log.AppendLine("FAIL  mirror  " + line); failed++; }
                    }
                    Directory.CreateDirectory(Path.GetDirectoryName(output));
                    using (var f = File.Create(output)) UndertaleIO.Write(f, data);
                }
            }
        }
        catch (Exception e) { log.AppendLine("ERROR " + e); failed++; }

        log.AppendLine("RESULT  ok=" + ok + "  failed=" + failed);
        File.WriteAllText(args[3], log.ToString());
        return failed == 0 ? 0 : 1;
    }

    static int Mirror(UndertaleData data, string[] pair)
    {
        int from = data.GameObjects.IndexOf(data.GameObjects.ByName(pair[0]));
        int to = data.GameObjects.IndexOf(data.GameObjects.ByName(pair[1]));
        if (from < 0 || to < 0) return 0;
        int count = 0;
        foreach (var obj in data.GameObjects)
        {
            var list = obj.Events[(int)EventType.Collision];
            var source = list.FirstOrDefault(e => e.EventSubtype == from);
            if (source == null || list.Any(e => e.EventSubtype == to)) continue;
            var copy = new UndertaleGameObject.Event { EventSubtype = (uint)to };
            foreach (var action in source.Actions)
            {
                var clone = new UndertaleGameObject.EventAction();
                foreach (var prop in typeof(UndertaleGameObject.EventAction).GetProperties())
                    if (prop.CanRead && prop.CanWrite && prop.GetIndexParameters().Length == 0)
                        prop.SetValue(clone, prop.GetValue(action));
                copy.Actions.Add(clone);
            }
            list.Add(copy);
            count++;
        }
        return count;
    }

    static string[] Files(string mod, string folder, string pattern)
    {
        string dir = Path.Combine(mod, folder);
        return Directory.Exists(dir)
            ? Directory.GetFiles(dir, pattern).OrderBy(f => f, StringComparer.Ordinal).ToArray()
            : new string[0];
    }

    static string[] Lines(string mod, string file)
    {
        string path = Path.Combine(mod, file);
        return File.Exists(path)
            ? File.ReadAllLines(path).Select(l => l.Trim()).Where(l => l.Length > 0 && !l.StartsWith("#")).ToArray()
            : new string[0];
    }

    static string Norm(string s) { return s.Replace("\r\n", "\n"); }

    static string Text(string file, string version)
    {
        return Norm(File.ReadAllText(file)).Replace("{{VERSION}}", version);
    }

    // A FIND text must occur exactly once, so a wrong or stale patch fails loudly.
    static string Apply(string source, string patch)
    {
        var blocks = Regex.Matches(patch, @"^@@(FIND|FINDALL|APPEND)\n(.*?)^@@END$",
            RegexOptions.Multiline | RegexOptions.Singleline);
        if (blocks.Count == 0) throw new Exception("no blocks");
        int n = 0;
        foreach (Match b in blocks)
        {
            n++;
            string kind = b.Groups[1].Value, body = b.Groups[2].Value;
            if (kind == "APPEND") { source += "\n" + body; continue; }
            string[] part = body.Split(new[] { "@@REPLACE\n" }, StringSplitOptions.None);
            if (part.Length != 2) throw new Exception("block " + n + " needs one @@REPLACE");
            string find = part[0].TrimEnd('\n'), repl = part[1].TrimEnd('\n');
            int at = source.IndexOf(find, StringComparison.Ordinal);
            if (at < 0) throw new Exception("block " + n + ": text not found");
            if (kind == "FINDALL") { source = source.Replace(find, repl); continue; }
            if (source.IndexOf(find, at + 1, StringComparison.Ordinal) >= 0)
                throw new Exception("block " + n + ": text found more than once");
            source = source.Substring(0, at) + repl + source.Substring(at + find.Length);
        }
        return source;
    }
}
