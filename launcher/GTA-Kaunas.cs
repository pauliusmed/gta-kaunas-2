using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

[assembly: AssemblyTitle("GTA Kaunas 2")]
[assembly: AssemblyDescription("Neoficialus GTA VI modų launcheris")]
[assembly: AssemblyProduct("GTA Kaunas 2")]
[assembly: AssemblyCompany("GTA Kaunas 2 community")]
[assembly: AssemblyCopyright("GPL-3.0-or-later")]
[assembly: AssemblyVersion("0.2.0.0")]
[assembly: AssemblyFileVersion("0.2.0.0")]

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
        private readonly bool _camera;
        private bool _busy;

        public MainForm()
        {
            _root = Application.StartupPath;
            _camera = Path.GetFileName(Application.ExecutablePath).IndexOf("Kamera", StringComparison.OrdinalIgnoreCase) >= 0
                || (!File.Exists(Path.Combine(_root, @"mods\lt_hook.dll")) && File.Exists(Path.Combine(_root, "lt_fp.dll")));
            _dll = _camera ? Path.Combine(_root, "lt_fp.dll") : Path.Combine(_root, @"mods\lt_hook.dll");

            Text = _camera ? "GTA Kaunas 2 - pirmo asmens kamera" : "GTA Kaunas 2 - lietuviu kalba";
            ClientSize = new Size(660, 500);
            StartPosition = FormStartPosition.CenterScreen;
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            BackColor = Color.FromArgb(14, 23, 32);
            ForeColor = Color.FromArgb(232, 241, 242);
            Font = new Font("Segoe UI", 9F);
            AutoScaleMode = AutoScaleMode.Dpi;

            try { Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); } catch { }

            Panel header = new Panel();
            header.SetBounds(0, 0, 660, 132);
            header.BackColor = _camera ? Color.FromArgb(16, 32, 48) : Color.FromArgb(16, 48, 35);
            Controls.Add(header);

            Label title = new Label();
            title.Text = "GTA KAUNAS 2";
            title.Font = new Font("Segoe UI", 26F, FontStyle.Bold);
            title.ForeColor = _camera ? Color.FromArgb(124, 192, 240) : Color.FromArgb(124, 240, 176);
            title.SetBounds(30, 22, 600, 52);
            header.Controls.Add(title);

            Label subtitle = new Label();
            subtitle.Text = _camera ? "PIRMO ASMENS KAMERA · NEOFICIALUS MODAS" : "LIETUVIŲ KALBA · NEOFICIALUS VERTIMAS";
            subtitle.Font = new Font("Segoe UI", 10F, FontStyle.Bold);
            subtitle.ForeColor = _camera ? Color.FromArgb(219, 233, 247) : Color.FromArgb(217, 247, 229);
            subtitle.SetBounds(32, 76, 600, 24);
            header.Controls.Add(subtitle);

            Label small = new Label();
            small.Text = _camera ? "Paleiskite žaidimą, o šis langas įkels kamerą." : "Paleiskite žaidimą, o šis langas įkels vertimą.";
            small.Font = new Font("Segoe UI", 9F);
            small.ForeColor = _camera ? Color.FromArgb(159, 180, 199) : Color.FromArgb(159, 199, 178);
            small.SetBounds(32, 100, 600, 22);
            header.Controls.Add(small);

            Panel card = new Panel();
            card.SetBounds(24, 152, 612, 284);
            card.BackColor = Color.FromArgb(21, 35, 46);
            Controls.Add(card);

            _status = new Label();
            _status.Text = "Laukiu žaidimo...";
            _status.Font = new Font("Segoe UI", 14F, FontStyle.Bold);
            _status.ForeColor = Color.FromArgb(255, 200, 87);
            _status.SetBounds(24, 18, 560, 30);
            card.Controls.Add(_status);

            _detail = new Label();
            _detail.Text = "Įsitikinkite, kad GTA VI paleistas ir veikia.";
            _detail.Font = new Font("Segoe UI", 9.5F);
            _detail.ForeColor = Color.FromArgb(201, 214, 223);
            _detail.SetBounds(24, 52, 560, 38);
            card.Controls.Add(_detail);

            _progress = new ProgressBar();
            _progress.SetBounds(24, 94, 560, 8);
            _progress.Style = ProgressBarStyle.Marquee;
            _progress.MarqueeAnimationSpeed = 30;
            card.Controls.Add(_progress);

            Label instructions = new Label();
            instructions.Text = "1. Paleiskite GTA VI kaip įprastai.\r\n2. Palaukite, kol pasirodys žaidimo meniu.\r\n3. Šis langas pats ras žaidimą ir įkels " + (_camera ? "kamerą." : "vertimą.");
            instructions.Font = new Font("Segoe UI", 9.5F);
            instructions.ForeColor = Color.FromArgb(201, 214, 223);
            instructions.SetBounds(24, 122, 560, 66);
            card.Controls.Add(instructions);

            _warning = new Label();
            _warning.Text = "SVARBU: neuždarykite lango, kol nepamatysite SĖKMĖ.";
            _warning.Font = new Font("Segoe UI", 9.5F, FontStyle.Bold);
            _warning.ForeColor = Color.FromArgb(255, 209, 102);
            _warning.SetBounds(24, 196, 560, 24);
            card.Controls.Add(_warning);

            _errorBox = new TextBox();
            _errorBox.Multiline = true;
            _errorBox.ReadOnly = true;
            _errorBox.ScrollBars = ScrollBars.Vertical;
            _errorBox.BorderStyle = BorderStyle.FixedSingle;
            _errorBox.BackColor = Color.FromArgb(12, 20, 28);
            _errorBox.ForeColor = Color.FromArgb(255, 138, 128);
            _errorBox.Font = new Font("Consolas", 8.5F);
            _errorBox.SetBounds(24, 226, 560, 46);
            _errorBox.Visible = false;
            card.Controls.Add(_errorBox);

            _retry = new Button();
            _retry.Text = "Bandyti dar kartą";
            _retry.Font = new Font("Segoe UI", 9F, FontStyle.Bold);
            _retry.SetBounds(24, 452, 160, 34);
            _retry.FlatStyle = FlatStyle.Flat;
            _retry.FlatAppearance.BorderSize = 0;
            _retry.BackColor = Color.FromArgb(31, 111, 74);
            _retry.ForeColor = Color.White;
            _retry.Click += RetryClick;
            Controls.Add(_retry);

            Button discord = new Button();
            discord.Text = "Discord";
            discord.Font = new Font("Segoe UI", 9F);
            discord.SetBounds(196, 452, 110, 34);
            discord.FlatStyle = FlatStyle.Flat;
            discord.FlatAppearance.BorderColor = Color.FromArgb(58, 79, 96);
            discord.BackColor = Color.FromArgb(42, 59, 74);
            discord.ForeColor = Color.FromArgb(232, 241, 242);
            discord.Click += delegate { OpenUrl("https://discord.com/invite/VhahX7hMwZ"); };
            Controls.Add(discord);

            Button close = new Button();
            close.Text = "Uždaryti";
            close.Font = new Font("Segoe UI", 9F);
            close.SetBounds(524, 452, 112, 34);
            close.FlatStyle = FlatStyle.Flat;
            close.FlatAppearance.BorderColor = Color.FromArgb(58, 79, 96);
            close.BackColor = Color.FromArgb(42, 59, 74);
            close.ForeColor = Color.FromArgb(232, 241, 242);
            close.Click += delegate { Close(); };
            Controls.Add(close);

            Label version = new Label();
            version.Text = "v0.2.0 · GPL-3.0 · neoficialus";
            version.Font = new Font("Segoe UI", 8F);
            version.ForeColor = Color.FromArgb(111, 135, 151);
            version.SetBounds(320, 462, 190, 20);
            Controls.Add(version);

            Shown += MainFormShown;
        }

        private async void MainFormShown(object sender, EventArgs e)
        {
            await StartFlow();
        }

        private async void RetryClick(object sender, EventArgs e)
        {
            await StartFlow();
        }

        private async Task StartFlow()
        {
            if (_busy) return;
            _busy = true;
            _retry.Enabled = false;
            _errorBox.Visible = false;
            _errorBox.Text = "";
            _progress.Visible = true;
            SetStatus("Laukiu žaidimo...", Color.FromArgb(255, 200, 87), "Laukiu, kol bus paleistas larp.exe (GTA VI).");
            try
            {
                if (!File.Exists(_dll)) throw new FileNotFoundException("Trūksta failo: " + _dll);

                Process game = await WaitForGame(TimeSpan.FromMinutes(5));
                if (game == null)
                {
                    SetStatus("Žaidimas nepaleistas", Color.FromArgb(255, 138, 128), "Paleiskite GTA VI ir spauskite „Bandyti dar kartą“.");
                    return;
                }

                SetStatus("Radau žaidimą", Color.FromArgb(124, 240, 176), "larp.exe PID " + game.Id + ". Ruošiuosi įkelti " + (_camera ? "kamerą." : "vertimą."));
                double age = 0;
                try { age = (DateTime.Now - game.StartTime).TotalSeconds; } catch { age = 0; }
                if (age < 12)
                {
                    int wait = (int)(12 - age) + 1;
                    for (int i = wait; i > 0; i--)
                    {
                        SetStatus("Laukiu starto patikrinimo", Color.FromArgb(255, 200, 87), "Dar " + i + " s, kad žaidimas praeitų ankstyvą patikrinimą.");
                        await Task.Delay(1000);
                    }
                }

                SetStatus(_camera ? "Įkeliu kamerą..." : "Įkeliu vertimą...", Color.FromArgb(91, 192, 235), _camera ? "Įkeliu lt_fp.dll į larp.exe." : "Įkeliu lt_hook.dll į larp.exe.");
                string output;
                int code = RunInject(game.Id, out output);
                if (code != 0)
                {
                    ShowError((_camera ? "Nepavyko įkelti kameros (exit " : "Nepavyko įkelti vertimo (exit ") + code + ").", output);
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
                _warning.Text = "Galite uždaryti šį langą.";
                _warning.ForeColor = Color.FromArgb(124, 240, 176);
            }
            catch (Exception ex)
            {
                ShowError("Įvyko klaida.", ex.Message);
            }
            finally
            {
                _progress.Visible = false;
                _retry.Enabled = true;
                _busy = false;
            }
        }

        private async Task<Process> WaitForGame(TimeSpan timeout)
        {
            DateTime deadline = DateTime.UtcNow + timeout;
            while (DateTime.UtcNow < deadline)
            {
                Process found = FindLarp();
                if (found != null) return found;
                await Task.Delay(500);
            }
            return null;
        }

        private Process FindLarp()
        {
            Process[] all = Process.GetProcessesByName("larp");
            Process best = null;
            foreach (Process p in all)
            {
                try
                {
                    string path = p.MainModule.FileName;
                    if (path != null && path.EndsWith(@"\bin\larp.exe", StringComparison.OrdinalIgnoreCase))
                    {
                        if (best == null || p.StartTime > best.StartTime) best = p;
                    }
                }
                catch { }
            }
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
            _status.Text = status;
            _status.ForeColor = color;
            _detail.Text = detail;
        }

        private void ShowError(string message, string details)
        {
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
            if (_busy)
            {
                DialogResult r = MessageBox.Show(this, "Dar vyksta įkėlimas. Uždarius langą įkėlimas gali neįvykti. Uždaryti?", "GTA Kaunas 2", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
                if (r != DialogResult.Yes) e.Cancel = true;
            }
            base.OnFormClosing(e);
        }
    }
}
