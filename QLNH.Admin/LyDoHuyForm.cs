namespace QLNH.Admin;

internal sealed class LyDoHuyForm : Form
{
    private readonly ComboBox _cbo = new() { DropDownStyle = ComboBoxStyle.DropDown, Width = 420, MaxLength = 300 };
    public string LyDo => _cbo.Text.Trim();

    public LyDoHuyForm(string maDatBan, string tenKhach)
    {
        AutoScaleDimensions = new SizeF(96F, 96F);
        AutoScaleMode = AutoScaleMode.Dpi;
        Text = "Lý do hủy đặt bàn";
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterParent;
        MaximizeBox = MinimizeBox = false;
        AutoSize = true;
        AutoSizeMode = AutoSizeMode.GrowAndShrink;
        Padding = new Padding(14);

        _cbo.Items.AddRange(new object[]
        {
            "Khách yêu cầu hủy",
            "Không nhận được tiền cọc",
            "Nhà hàng không sắp xếp được bàn",
            "Thông tin đặt bàn không hợp lệ"
        });

        var lbl = new Label
        {
            Text = $"Phiếu {maDatBan} - {tenKhach}\nNhập lý do hủy:",
            AutoSize = true,
            MaximumSize = new Size(420, 0),
            Margin = new Padding(0, 0, 0, 8)
        };

        var btnOk = new Button { Text = "Xác nhận hủy", AutoSize = true, BackColor = Color.Firebrick, ForeColor = Color.White, FlatStyle = FlatStyle.Flat };
        var btnCancel = new Button { Text = "Bỏ qua", AutoSize = true, DialogResult = DialogResult.Cancel };
        btnOk.Click += (_, _) =>
        {
            if (LyDo.Length == 0)
            {
                MessageBox.Show("Hãy nhập lý do hủy.", "Thiếu lý do", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            DialogResult = DialogResult.OK;
        };
        AcceptButton = btnOk;
        CancelButton = btnCancel;

        var btns = new FlowLayoutPanel { AutoSize = true, Margin = new Padding(0, 10, 0, 0) };
        btns.Controls.AddRange(new Control[] { btnOk, btnCancel });

        var panel = new FlowLayoutPanel { AutoSize = true, FlowDirection = FlowDirection.TopDown, WrapContents = false, Dock = DockStyle.Fill };
        panel.Controls.AddRange(new Control[] { lbl, _cbo, btns });
        Controls.Add(panel);
    }
}
