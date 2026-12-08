using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;

[assembly: AssemblyTitle("GTA KAUNAS 2")]
[assembly: AssemblyDescription("GTA KAUNAS 2 - neoficialus GTA VI modų launcheris")]
[assembly: AssemblyProduct("GTA KAUNAS 2")]
[assembly: AssemblyCompany("GTA KAUNAS 2 community")]
[assembly: AssemblyCopyright("GPL-3.0-or-later")]
[assembly: AssemblyVersion("0.3.1.0")]
[assembly: AssemblyFileVersion("0.3.1.0")]

namespace GtaKaunas
{
    internal static class Program
    {
        [STAThread]
        private static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new MainForm());
        }
    }

    internal sealed class MainForm : Form
    {
        private readonly Label _status;
        private readonly Label _detail;
        private readonly Label _warning;
        private readonly ProgressBar _progress;
        private readonly TextBox _errorBox;
        private readonly Button _retry;
        private readonly string _root;
        private readonly string _dll;
        private readonly string _logPath;
        private readonly bool _camera;
        private CancellationTokenSource _cancel;
        private System.Windows.Forms.Timer _autoClose;
        private bool _closing;
        private bool _busy;

        public MainForm()
        {
            _root = Application.StartupPath;
            _logPath = Path.Combine(_root, "launcher.log");
            _camera = Path.GetFileName(Application.ExecutablePath).IndexOf("Kamera", StringComparison.OrdinalIgnoreCase) >= 0
                || (!File.Exists(Path.Combine(_root, @"mods\lt_hook.dll")) && File.Exists(Path.Combine(_root, "lt_fp.dll")));
            _dll = _camera ? Path.Combine(_root, "lt_fp.dll") : Path.Combine(_root, @"mods\lt_hook.dll");

            Text = _camera ? "GTA KAUNAS 2 - KAMERA" : "GTA KAUNAS 2";
            ClientSize = new Size(680, 560);
            MinimumSize = new Size(700, 620);
            StartPosition = FormStartPosition.CenterScreen;
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            TopMost = true;
            ShowInTaskbar = true;
            BackColor = Color.FromArgb(14, 23, 32);
            ForeColor = Color.FromArgb(232, 241, 242);
            Font = new Font("Segoe UI", 9F);
            AutoScaleMode = AutoScaleMode.Dpi;

            try { Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); } catch { }

            TableLayoutPanel root = new TableLayoutPanel();
            root.Dock = DockStyle.Fill;
            root.ColumnCount = 1;
            root.RowCount = 3;
            root.BackColor = BackColor;
            root.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100F));
            root.RowStyles.Add(new RowStyle(SizeType.AutoSize));
            root.RowStyles.Add(new RowStyle(SizeType.Percent, 100F));
            root.RowStyles.Add(new RowStyle(SizeType.AutoSize));
            Controls.Add(root);

            Panel header = new Panel();
            header.Dock = DockStyle.Fill;
            header.AutoSize = true;
            header.Margin = new Padding(0);
            header.BackColor = _camera ? Color.FromArgb(16, 32, 48) : Color.FromArgb(16, 48, 35);
            root.Controls.Add(header, 0, 0);

            TableLayoutPanel headerLayout = new TableLayoutPanel();
            headerLayout.Dock = DockStyle.Fill;
            headerLayout.AutoSize = true;
            headerLayout.ColumnCount = 1;
            headerLayout.RowCount = 3;
            headerLayout.Padding = new Padding(30, 18, 30, 14);
            headerLayout.BackColor = Color.Transparent;
            headerLayout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100F));
            for (int i = 0; i < 3; i++) headerLayout.RowStyles.Add(new RowStyle(SizeType.AutoSize));
            header.Controls.Add(headerLayout);

            Label title = new Label();
            title.Text = "GTA KAUNAS 2";
            title.Font = new Font("Segoe UI", 26F, FontStyle.Bold);
            title.ForeColor = _camera ? Color.FromArgb(124, 192, 240) : Color.FromArgb(124, 240, 176);
            title.AutoSize = true;
            title.Margin = new Padding(0);
            headerLayout.Controls.Add(title, 0, 0);

            Label subtitle = new Label();
            subtitle.Text = _camera ? "PIRMO ASMENS KAMERA · NEOFICIALUS MODAS" : "LIETUVIŲ KALBA · NEOFICIALUS VERTIMAS";
            subtitle.Font = new Font("Segoe UI", 10F, FontStyle.Bold);
            subtitle.ForeColor = _camera ? Color.FromArgb(219, 233, 247) : Color.FromArgb(217, 247, 229);
            subtitle.AutoSize = true;
            subtitle.Margin = new Padding(2, 4, 0, 0);
            headerLayout.Controls.Add(subtitle, 0, 1);

            Label small = new Label();
            small.Text = _camera ? "Paleiskite žaidimą, o šis langas įkels kamerą." : "Paleiskite žaidimą, o šis langas įkels vertimą.";
            small.Font = new Font("Segoe UI", 9F);
            small.ForeColor = _camera ? Color.FromArgb(159, 180, 199) : Color.FromArgb(159, 199, 178);
            small.AutoSize = true;
            small.Margin = new Padding(2, 2, 0, 0);
            headerLayout.Controls.Add(small, 0, 2);

            Panel card = new Panel();
            card.Dock = DockStyle.Fill;
            card.Margin = new Padding(24, 16, 24, 8);
            card.BackColor = Color.FromArgb(21, 35, 46);
            root.Controls.Add(card, 0, 1);

            TableLayoutPanel cardLayout = new TableLayoutPanel();
            cardLayout.Dock = DockStyle.Fill;
            cardLayout.AutoSize = true;
            cardLayout.ColumnCount = 1;
            cardLayout.RowCount = 6;
            cardLayout.Padding = new Padding(24, 18, 24, 18);
            cardLayout.BackColor = Color.Transparent;
            cardLayout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100F));
            for (int i = 0; i < 6; i++) cardLayout.RowStyles.Add(new RowStyle(SizeType.AutoSize));
            card.Controls.Add(cardLayout);

            _status = new Label();
            _status.Text = "Laukiu žaidimo...";
            _status.Font = new Font("Segoe UI", 14F, FontStyle.Bold);
            _status.ForeColor = Color.FromArgb(255, 200, 87);
            _status.AutoSize = true;
            _status.Margin = new Padding(0);
            cardLayout.Controls.Add(_status, 0, 0);

            _detail = new Label();
            _detail.Text = "Įsitikinkite, kad GTA VI paleistas ir veikia.";
            _detail.Font = new Font("Segoe UI", 9.5F);
            _detail.ForeColor = Color.FromArgb(201, 214, 223);
            _detail.AutoSize = true;
            _detail.Margin = new Padding(0, 6, 0, 0);
            cardLayout.Controls.Add(_detail, 0, 1);

            _progress = new ProgressBar();
            _progress.Dock = DockStyle.Fill;
            _progress.MaximumSize = new Size(0, 12);
            _progress.MinimumSize = new Size(0, 12);
            _progress.Margin = new Padding(0, 10, 0, 10);
            _progress.Style = ProgressBarStyle.Marquee;
            _progress.MarqueeAnimationSpeed = 30;
            cardLayout.Controls.Add(_progress, 0, 2);

            Label instructions = new Label();
            instructions.Text = "1. Paleiskite GTA VI kaip įprastai.\r\n2. Palaukite, kol pasirodys žaidimo meniu.\r\n3. Šis langas pats ras žaidimą ir įkels " + (_camera ? "kamerą." : "vertimą.");
            instructions.Font = new Font("Segoe UI", 9.5F);
            instructions.ForeColor = Color.FromArgb(201, 214, 223);
            instructions.AutoSize = true;
            instructions.Margin = new Padding(0, 2, 0, 0);
            cardLayout.Controls.Add(instructions, 0, 3);

            _warning = new Label();
            _warning.Text = "SVARBU: neuždarykite lango, kol nepamatysite SĖKMĖ.";
            _warning.Font = new Font("Segoe UI", 9.5F, FontStyle.Bold);
            _warning.ForeColor = Color.FromArgb(255, 209, 102);
            _warning.AutoSize = true;
            _warning.Margin = new Padding(0, 10, 0, 0);
            cardLayout.Controls.Add(_warning, 0, 4);

            _errorBox = new TextBox();
            _errorBox.Multiline = true;
            _errorBox.ReadOnly = true;
            _errorBox.ScrollBars = ScrollBars.Vertical;
            _errorBox.BorderStyle = BorderStyle.FixedSingle;
            _errorBox.BackColor = Color.FromArgb(12, 20, 28);
            _errorBox.ForeColor = Color.FromArgb(255, 138, 128);
            _errorBox.Font = new Font("Consolas", 8.5F);
            _errorBox.Dock = DockStyle.Fill;
            _errorBox.MinimumSize = new Size(0, 60);
            _errorBox.Margin = new Padding(0, 10, 0, 0);
            _errorBox.Visible = false;
            cardLayout.Controls.Add(_errorBox, 0, 5);

            TableLayoutPanel buttons = new TableLayoutPanel();
            buttons.Dock = DockStyle.Fill;
            buttons.AutoSize = true;
            buttons.ColumnCount = 5;
            buttons.RowCount = 1;
            buttons.Padding = new Padding(24, 6, 24, 14);
            buttons.BackColor = BackColor;
            buttons.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
            buttons.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
            buttons.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100F));
            buttons.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
            buttons.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
            buttons.RowStyles.Add(new RowStyle(SizeType.AutoSize));
            root.Controls.Add(buttons, 0, 2);

            _retry = new Button();
            _retry.Text = "Bandyti dar kartą";
            _retry.Font = new Font("Segoe UI", 9F, FontStyle.Bold);
            _retry.AutoSize = true;
            _retry.MinimumSize = new Size(150, 34);
            _retry.Margin = new Padding(0, 0, 8, 0);
            _retry.FlatStyle = FlatStyle.Flat;
            _retry.FlatAppearance.BorderSize = 0;
            _retry.BackColor = Color.FromArgb(31, 111, 74);
            _retry.ForeColor = Color.White;
            _retry.Click += RetryClick;
            buttons.Controls.Add(_retry, 0, 0);

            Button discord = new Button();
            discord.Text = "Discord";
            discord.Font = new Font("Segoe UI", 9F);
            discord.AutoSize = true;
            discord.MinimumSize = new Size(110, 34);
            discord.Margin = new Padding(0);
            discord.FlatStyle = FlatStyle.Flat;
            discord.FlatAppearance.BorderColor = Color.FromArgb(58, 79, 96);
            discord.BackColor = Color.FromArgb(42, 59, 74);
            discord.ForeColor = Color.FromArgb(232, 241, 242);
            discord.Click += delegate { OpenUrl("https://discord.com/invite/VhahX7hMwZ"); };
            buttons.Controls.Add(discord, 1, 0);

            Label version = new Label();
            version.Text = "v0.3.1 · GPL-3.0 · neoficialus";
            version.Font = new Font("Segoe UI", 8F);
            version.ForeColor = Color.FromArgb(111, 135, 151);
            version.AutoSize = true;
            version.Anchor = AnchorStyles.Left;
            version.Margin = new Padding(0, 0, 16, 0);
            buttons.Controls.Add(version, 3, 0);

            Button close = new Button();
            close.Text = "Uždaryti";
            close.Font = new Font("Segoe UI", 9F);
            close.AutoSize = true;
            close.MinimumSize = new Size(110, 34);
            close.Margin = new Padding(0);
            close.FlatStyle = FlatStyle.Flat;
            close.FlatAppearance.BorderColor = Color.FromArgb(58, 79, 96);
            close.BackColor = Color.FromArgb(42, 59, 74);
            close.ForeColor = Color.FromArgb(232, 241, 242);
            close.Click += delegate { Close(); };
            buttons.Controls.Add(close, 4, 0);

            cardLayout.SizeChanged += delegate
            {
                int width = Math.Max(200, cardLayout.ClientSize.Width - cardLayout.Padding.Horizontal);
                _status.MaximumSize = new Size(width, 0);
                _detail.MaximumSize = new Size(width, 0);
                instructions.MaximumSize = new Size(width, 0);
                _warning.MaximumSize = new Size(width, 0);
            };

            Shown += MainFormShown;
            KeyPreview = true;
            KeyDown += delegate(object s, KeyEventArgs e) { if (e.KeyCode == Keys.Escape) Close(); };
        }

        private async void MainFormShown(object sender, EventArgs e)
        {
            Activate();
            BringToFront();
            await StartFlow();
        }

        private async void RetryClick(object sender, EventArgs e)
        {
            if (_busy)
            {
                if (_cancel != null) _cancel.Cancel();
                return;
            }
            await StartFlow();
        }

        private async Task StartFlow()
        {
            if (_busy) return;
            _busy = true;
            Log("start; exe=" + Application.ExecutablePath);
            _cancel = new CancellationTokenSource();
            CancellationToken token = _cancel.Token;
            _retry.Text = "Atšaukti laukimą";
            _retry.Enabled = true;
            _errorBox.Visible = false;
            _errorBox.Text = "";
            _progress.Visible = true;
            SetStatus("Ieškau žaidimo...", Color.FromArgb(255, 200, 87), "Paleiskite GTA VI. Programa pati patikrins kas 30 s.");
            try
            {
                if (!File.Exists(_dll)) throw new FileNotFoundException("Trūksta failo: " + _dll);

                Process game = null;
                while (game == null)
                {
                    token.ThrowIfCancellationRequested();
                    SetStatus("Ieškau žaidimo...", Color.FromArgb(255, 200, 87), "Paleiskite GTA VI. Programa pati patikrins kas 30 s.");
                    game = await Task.Run(() => FindGame());
                    if (game != null) break;
                    for (int left = 30; left > 0; left--)
                    {
                        token.ThrowIfCancellationRequested();
                        SetStatus("Žaidimas nepaleistas", Color.FromArgb(255, 200, 87),
                            "Paleiskite GTA VI. Bandysiu dar kartą po " + left + " s. Jei norite nustoti laukti, spauskite „Atšaukti laukimą“.");
                        await Task.Delay(1000, token);
                    }
                }

                _retry.Text = "Atšaukti laukimą";
                _retry.Enabled = true;
                string gamePath = "";
                try { gamePath = game.MainModule.FileName; } catch { }
                Log("found " + game.ProcessName + " pid=" + game.Id + " path=" + gamePath);
                SetStatus("Radau žaidimą", Color.FromArgb(124, 240, 176), game.ProcessName + " PID " + game.Id + ". Ruošiuosi įkelti " + (_camera ? "kamerą." : "vertimą."));

                // Palaukiame, kol žaidimas sukraus atvaizdą (didelė atmintis) arba sukurs langą.
                for (int i = 0; i < 180; i++)
                {
                    token.ThrowIfCancellationRequested();
                    bool windowReady = false;
                    long memory = 0;
                    double age = 0;
                    try { windowReady = game.MainWindowHandle != IntPtr.Zero; } catch { }
                    try { memory = game.WorkingSet64; } catch { }
                    try { age = (DateTime.Now - game.StartTime).TotalSeconds; } catch { age = i; }
                    bool ready = age >= 15 && (memory > 1500000000 || (windowReady && age >= 20));
                    if (ready) { Log("game ready; age=" + (int)age + " memory=" + memory + " window=" + windowReady); break; }
                    if (i >= 120) { Log("game readiness timeout; age=" + (int)age + " memory=" + memory + " window=" + windowReady); break; }
                    if (i % 10 == 0) Log("waiting for game; age=" + (int)age + " memory=" + memory + " window=" + windowReady);
                    SetStatus("Laukiu žaidimo paruošimo", Color.FromArgb(255, 200, 87),
                        "Palaukite, kol GTA VI užsikraus. Laukdamas dar " + (180 - i) + " s.");
                    await Task.Delay(1000, token);
                }

                SetStatus(_camera ? "Įkeliu kamerą..." : "Įkeliu vertimą...", Color.FromArgb(91, 192, 235), _camera ? "Įkeliu lt_fp.dll į larp.exe." : "Įkeliu lt_hook.dll į larp.exe.");
                _retry.Text = "Bandyti dar kartą";
                _retry.Enabled = false;
                Log("injecting " + _dll);
                DateTime reportBefore = GetReportTime();
                string output = "";
                int code = await Task.Run(() =>
                {
                    string injectOutput;
                    int injectCode = RunInject(game.Id, out injectOutput);
                    output = injectOutput;
                    return injectCode;
                });
                if (code != 0)
                {
                    Log("inject failed: " + output);
                    ShowError((_camera ? "Nepavyko įkelti kameros (exit " : "Nepavyko įkelti vertimo (exit ") + code + ").", output);
                    return;
                }
                Log("inject ok");

                if (!_camera && !await WaitForTranslationHooks(token, reportBefore))
                {
                    Log("translation hooks not installed");
                    SetStatus("Modas įkeltas, bet vertimas dar neaktyvus", Color.FromArgb(255, 200, 87),
                        "Palaukite, kol žaidimas bus meniu, ir paleiskite launcherį dar kartą. Jei nepadeda, žr. launcher.log ir lt_hook.log.");
                    _warning.Text = "Vertimas dar neįsijungė. Neuždarykite žaidimo — pirmiau pabandykite dar kartą.";
                    _warning.ForeColor = Color.FromArgb(255, 209, 102);
                    return;
                }

                if (_camera)
                {
                    SetStatus("SĖKMĖ! Kamera įkelta", Color.FromArgb(124, 240, 176), "Žaidime spauskite F5 arba LB + RB, kad perjungtumėte vaizdą.");
                }
                else
                {
                    SetStatus("SĖKMĖ! Vertimas įkeltas", Color.FromArgb(124, 240, 176), "Atidarykite žaidimo meniu ar telefoną iš naujo. Jau atvaizduotas tekstas gali likti angliškas.");
                }
                _warning.Text = "Galite uždaryti šį langą. Jis užsidarys po 5 s.";
                _warning.ForeColor = Color.FromArgb(124, 240, 176);
                ScheduleAutoClose();
            }
            catch (OperationCanceledException)
            {
                if (!_closing && !IsDisposed)
                {
                    _retry.Text = "Bandyti dar kartą";
                    SetStatus("Laukimas atšauktas", Color.FromArgb(255, 200, 87), "Žaidimas nepaleistas. Paleiskite GTA VI ir spauskite „Bandyti dar kartą“.");
                }
            }
            catch (Exception ex)
            {
                ShowError("Įvyko klaida.", ex.Message);
            }
            finally
            {
                if (!_closing && !IsDisposed)
                {
                        _progress.Visible = false;
                    _retry.Enabled = true;
                    if (_retry.Text == "Atšaukti laukimą") _retry.Text = "Bandyti dar kartą";
                    _busy = false;
                }
                if (_cancel != null) { _cancel.Dispose(); _cancel = null; }
            }
        }

        private void ScheduleAutoClose()
        {
            try
            {
                _autoClose = new System.Windows.Forms.Timer();
                _autoClose.Interval = 5000;
                _autoClose.Tick += delegate { _autoClose.Stop(); Close(); };
                _autoClose.Start();
            }
            catch { }
        }

        private void Log(string message)
        {
            try { File.AppendAllText(_logPath, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " " + message + "\r\n"); } catch { }
        }

        private static string HookReportPath
        {
            get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"darner\arabic_report.json"); }
        }

        private static DateTime GetReportTime()
        {
            try { return File.GetLastWriteTimeUtc(HookReportPath); } catch { return DateTime.MinValue; }
        }

        private static bool TryReadHookStatus(out int hooks)
        {
            hooks = -1;
            try
            {
                if (!File.Exists(HookReportPath)) return false;
                string text = File.ReadAllText(HookReportPath);
                int index = text.IndexOf("\"hooks_installed\"");
                if (index < 0) return false;
                int colon = text.IndexOf(':', index);
                if (colon < 0) return false;
                int start = colon + 1;
                while (start < text.Length && !char.IsDigit(text[start])) start++;
                int end = start;
                while (end < text.Length && char.IsDigit(text[end])) end++;
                if (start == end) return false;
                hooks = int.Parse(text.Substring(start, end - start));
                return true;
            }
            catch { return false; }
        }

        private async Task<bool> WaitForTranslationHooks(CancellationToken token, DateTime reportBefore)
        {
            for (int i = 0; i < 60; i++)
            {
                token.ThrowIfCancellationRequested();
                int hooks;
                if (File.Exists(HookReportPath) && GetReportTime() > reportBefore && TryReadHookStatus(out hooks) && hooks >= 3)
                {
                    Log("translation hooks installed: " + hooks);
                    return true;
                }
                await Task.Delay(500, token);
            }
            return false;
        }

        private Process FindGame()
        {
            string[] names = { "larp", "darner", "victory", "revictory" };
            Process best = null;
            long bestMemory = -1;
            foreach (string name in names)
            {
                Process[] all;
                try { all = Process.GetProcessesByName(name); } catch { continue; }
                foreach (Process p in all)
                {
                    try
                    {
                        if (p.Id == Process.GetCurrentProcess().Id) continue;
                        long memory = 0;
                        try { memory = p.WorkingSet64; } catch { }
                        if (best == null || memory > bestMemory)
                        {
                            best = p;
                            bestMemory = memory;
                        }
                    }
                    catch { }
                }
            }
            if (best != null) Log("candidate " + best.ProcessName + " pid=" + best.Id + " memory=" + bestMemory);
            return best;
        }

        private int RunInject(int pid, out string output)
        {
            output = InjectDll(pid, _dll);
            return output == null ? 0 : 1;
        }

        [DllImport("kernel32", SetLastError = true)]
        private static extern IntPtr OpenProcess(uint access, bool inherit, int pid);

        [DllImport("kernel32", SetLastError = true)]
        private static extern IntPtr VirtualAllocEx(IntPtr process, IntPtr address, UIntPtr size, uint type, uint protect);

        [DllImport("kernel32", SetLastError = true)]
        private static extern bool VirtualFreeEx(IntPtr process, IntPtr address, UIntPtr size, uint type);

        [DllImport("kernel32", SetLastError = true)]
        private static extern bool WriteProcessMemory(IntPtr process, IntPtr address, byte[] buffer, UIntPtr size, out UIntPtr written);

        [DllImport("kernel32", SetLastError = true)]
        private static extern IntPtr CreateRemoteThread(IntPtr process, IntPtr attributes, UIntPtr stackSize, IntPtr start, IntPtr parameter, uint flags, IntPtr threadId);

        [DllImport("kernel32", SetLastError = true)]
        private static extern uint WaitForSingleObject(IntPtr handle, uint milliseconds);

        [DllImport("kernel32", SetLastError = true)]
        private static extern bool GetExitCodeThread(IntPtr thread, out uint code);

        [DllImport("kernel32", SetLastError = true)]
        private static extern bool CloseHandle(IntPtr handle);

        [DllImport("kernel32", CharSet = CharSet.Ansi, SetLastError = true)]
        private static extern IntPtr GetProcAddress(IntPtr module, string name);

        [DllImport("kernel32", CharSet = CharSet.Unicode, SetLastError = true)]
        private static extern IntPtr GetModuleHandleW(string name);

        private static string InjectDll(int pid, string dll)
        {
            const uint ProcessAccess = 0x043A;
            const uint MemCommitReserve = 0x3000;
            const uint PageReadWrite = 0x04;
            const uint MemRelease = 0x8000;
            const uint WaitTimeout = 0x102;

            IntPtr process = OpenProcess(ProcessAccess, false, pid);
            if (process == IntPtr.Zero)
            {
                int error = Marshal.GetLastWin32Error();
                return "OpenProcess klaida " + error + ". Paleiskite launcherį tokiomis pačiomis teisėmis kaip žaidimą (be administratoriaus, jei žaidimas be jo).";
            }

            IntPtr remote = IntPtr.Zero;
            IntPtr thread = IntPtr.Zero;
            try
            {
                byte[] path = Encoding.Unicode.GetBytes(dll + "\0");
                remote = VirtualAllocEx(process, IntPtr.Zero, (UIntPtr)path.Length, MemCommitReserve, PageReadWrite);
                if (remote == IntPtr.Zero)
                {
                    return "VirtualAllocEx klaida " + Marshal.GetLastWin32Error();
                }

                UIntPtr written;
                if (!WriteProcessMemory(process, remote, path, (UIntPtr)path.Length, out written))
                {
                    return "WriteProcessMemory klaida " + Marshal.GetLastWin32Error();
                }

                IntPtr kernel32 = GetModuleHandleW("kernel32.dll");
                IntPtr loadLibrary = kernel32 == IntPtr.Zero ? IntPtr.Zero : GetProcAddress(kernel32, "LoadLibraryW");
                if (loadLibrary == IntPtr.Zero)
                {
                    return "LoadLibraryW adresas nerastas";
                }

                thread = CreateRemoteThread(process, IntPtr.Zero, UIntPtr.Zero, loadLibrary, remote, 0, IntPtr.Zero);
                if (thread == IntPtr.Zero)
                {
                    return "CreateRemoteThread klaida " + Marshal.GetLastWin32Error();
                }

                uint wait = WaitForSingleObject(thread, 30000);
                if (wait == WaitTimeout)
                {
                    return "LoadLibraryW neatsakė per 30 s (loader lock?). Bandykite dar kartą, kai žaidimas bus meniu.";
                }

                uint code;
                if (!GetExitCodeThread(thread, out code))
                {
                    return "GetExitCodeThread klaida " + Marshal.GetLastWin32Error();
                }
                if (code == 0)
                {
                    return "LoadLibraryW grąžino NULL — DLL neįsikrovė. Patikrinkite, ar tai 64-bit procesas.";
                }
                return null;
            }
            finally
            {
                if (thread != IntPtr.Zero) CloseHandle(thread);
                if (remote != IntPtr.Zero) VirtualFreeEx(process, remote, UIntPtr.Zero, MemRelease);
                CloseHandle(process);
            }
        }

        private void SetStatus(string status, Color color, string detail)
        {
            if (_closing || IsDisposed) return;
            _status.Text = status;
            _status.ForeColor = color;
            _detail.Text = detail;
        }

        private void ShowError(string message, string details)
        {
            if (_closing || IsDisposed) return;
            SetStatus("KLAIDA", Color.FromArgb(255, 138, 128), message);
            _warning.Text = "Neuždarykite lango. Palaukite, kol žaidimas bus meniu, ir spauskite „Bandyti dar kartą“.";
            _warning.ForeColor = Color.FromArgb(255, 209, 102);
            _errorBox.Text = details;
            _errorBox.Visible = true;
        }

        private static void OpenUrl(string url)
        {
            try { Process.Start(url); } catch { }
        }

        protected override void OnFormClosing(FormClosingEventArgs e)
        {
            _closing = true;
            if (_autoClose != null) { try { _autoClose.Stop(); } catch { } }
            if (_cancel != null) { try { _cancel.Cancel(); } catch { } }
            base.OnFormClosing(e);
        }
    }
}
