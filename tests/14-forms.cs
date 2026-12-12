// Windows Forms becomes SwiftUI. Not run by the tests, only converted and compiled.
// no output
using System;
using System.Drawing;
using System.Windows.Forms;

class MainForm : Form                                              //= class MainForm: CSForm
{
    readonly TextBox name = new TextBox();
    readonly Label result;
    readonly Button go = new Button();
    readonly ListBox list = new ListBox { Top = 120, Width = 200 };
    readonly CheckBox loud = new CheckBox { Text = "Loud", Top = 60 };
    readonly ComboBox kind = new ComboBox { Top = 80 };
    readonly Timer timer = new Timer();
    int clicks;

    public MainForm()
    {
        Text = "Greeter";                                          //= self.text = "Greeter"
        ClientSize = new Size(300, 400);
        StartPosition = FormStartPosition.CenterScreen;            //! SwiftUI decides this itself
        name.SetBounds(10, 10, 200, 24);
        result = new Label { Location = new Point(10, 100), AutoSize = true, ForeColor = Color.Blue };
        go.Text = "Go";
        go.Top = 40;
        go.BackColor = Color.FromArgb(0, 120, 215);
        go.Font = new Font("Segoe UI", 10, FontStyle.Bold);
        go.Click += Go_Click;                                      //= self.go.click.append(
        go.Anchor = AnchorStyles.Top | AnchorStyles.Left;
        loud.CheckedChanged += (s, e) => Greet();
        kind.Items.AddRange(new object[] { "Hello", "Bye" });
        kind.SelectedIndex = 0;
        list.DoubleClick += (s, e) => name.Text = (string)list.SelectedItem;   //= self.list.doubleClick.append(
        timer.Interval = 1000;                                     //! count in seconds
        timer.Tick += delegate { Text = DateTime.Now.ToString("HH:mm:ss"); };
        timer.Start();
        Controls.Add(name);
        Controls.AddRange(new Control[] { go, result, list, loud, kind });
        Load += (s, e) => name.Focus();
    }

    void Go_Click(object sender, EventArgs e)
    {
        clicks++;
        if (name.Text.Trim() == "") { MessageBox.Show("Type a name first.", "Greeter"); return; }   //! The code goes on at once
        Greet();
        list.Items.Add(name.Text + " " + clicks);
        ((Button)sender).Enabled = clicks < 5;
        name.Clear();
    }

    void Greet()
    {
        string text = kind.SelectedItem + " " + name.Text;
        result.Text = loud.Checked ? text.ToUpper() + "!" : text;
        result.Visible = name.Text != "";
    }
}

static class Program
{
    [STAThread]
    static void Main()
    {
        Application.EnableVisualStyles();
        Application.Run(new MainForm());                           //= CSScreen.run(
    }
}
