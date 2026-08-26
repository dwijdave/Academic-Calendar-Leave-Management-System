<%@ Page Language="C#" AutoEventWireup="true" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
<title>Academic Calendar & Leave Management</title>
<!-- Black and White Modern Split-Panel UI -->
<style>
body {
    font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
    background-color: #ffffff;
    color: #000000;
    margin: 0;
    padding: 40px 20px;
}

.dashboard-card {
    background-color: #ffffff;
    max-width: 900px;
    margin: 0 auto;
    padding: 30px;
    border-radius: 12px;
    border: 2px solid #000000;
}

.header-banner {
    border-bottom: 2px solid #000000;
    padding-bottom: 15px;
    margin-bottom: 25px;
}

h2 {
    color: #000000;
    margin: 0;
    font-size: 22px;
    font-weight: 700;
    letter-spacing: -0.5px;
}

/* Split-panel layout for Form view */
.split-grid {
    display: flex;
    gap: 30px;
    align-items: flex-start;
}

.form-column {
    flex: 1;
}

.summary-column {
    flex: 1;
}

.form-group {
    margin-bottom: 18px;
}

.form-group label {
    display: block;
    font-size: 13px;
    font-weight: 700;
    color: #000000;
    margin-bottom: 6px;
    text-transform: uppercase;
    letter-spacing: 0.5px;
}

.input-control {
    width: 100%;
    padding: 10px 14px;
    border: 1px solid #000000;
    border-radius: 6px;
    font-size: 14px;
    box-sizing: border-box;
    background-color: #ffffff;
    color: #000000;
}

.input-control:focus {
    border-color: #000000;
    outline: none;
    box-shadow: 0 0 0 2px #000000;
}

.date-badge {
    display: inline-block;
    background-color: #000000;
    color: #ffffff;
    padding: 6px 14px;
    border-radius: 20px;
    font-weight: 700;
    font-size: 14px;
}

.btn-action {
    width: 100%;
    background-color: #000000;
    color: #ffffff;
    border: 1px solid #000000;
    padding: 12px;
    font-size: 15px;
    font-weight: 700;
    border-radius: 6px;
    cursor: pointer;
    margin-top: 10px;
}

.btn-action:hover {
    background-color: #333333;
}

.calendar-wrapper {
    max-width: 450px;
    margin: 0 auto;
}

.calendar-style {
    border: 1px solid #000000 !important;
    border-radius: 8px;
    overflow: hidden;
    width: 100% !important;
    background-color: #ffffff;
    color: #000000;
}

.success-panel {
    background: #f0f0f0;
    border: 1px solid #000000;
    color: #000000;
    padding: 20px;
    border-radius: 8px;
    font-size: 14px;
    line-height: 1.7;
}

.checkbox-container {
    display: flex;
    align-items: center;
    color: #000000;
    font-size: 14px;
    margin-top: 5px;
}
</style>

<!-- C# Server Code -->
<script runat="server">
protected void Page_Load(object sender, EventArgs e)
{
    if (!IsPostBack)
    {
        // Retrieve saved name from Cookie if it exists
        HttpCookie empCookie = Request.Cookies["EmpNameCookie"];
        if (empCookie != null)
        {
            txtEmployeeName.Text = empCookie.Value;
            chkRemember.Checked = true;
        }
    }
}

protected void calLeaveDate_SelectionChanged(object sender, EventArgs e)
{
    lblSelectedDate.Text = "Selected Date: " + calLeaveDate.SelectedDate.ToString("dd-MM-yyyy");
    lblSelectedDate.ForeColor = System.Drawing.Color.Black;
}

protected void btnApplyLeave_Click(object sender, EventArgs e)
{
    if (calLeaveDate.SelectedDate != DateTime.MinValue)
    {
        lblLeaveDate.Text = calLeaveDate.SelectedDate.ToString("dd-MM-yyyy");
        pnlCalendar.Visible = false;
        pnlForm.Visible = true;
    }
    else
    {
        lblSelectedDate.ForeColor = System.Drawing.Color.Black;
        lblSelectedDate.Text = "Please select a date from the calendar first.";
    }
}

protected void btnSubmit_Click(object sender, EventArgs e)
{
    // Basic Validation
    if (string.IsNullOrWhiteSpace(txtEmployeeName.Text))
    {
        pnlSummary.Visible = true;
        lblMessage.ForeColor = System.Drawing.Color.Black;
        lblMessage.Text = "Please enter Employee Name.";
        return;
    }

    if (ddlLeaveType.SelectedValue == "")
    {
        pnlSummary.Visible = true;
        lblMessage.ForeColor = System.Drawing.Color.Black;
        lblMessage.Text = "Please select a Leave Type.";
        return;
    }

    // Cookie Logic
    if (chkRemember.Checked)
    {
        HttpCookie cookie = new HttpCookie("EmpNameCookie", txtEmployeeName.Text);
        cookie.Expires = DateTime.Now.AddDays(30);
        Response.Cookies.Add(cookie);
    }
    else
    {
        if (Request.Cookies["EmpNameCookie"] != null)
        {
            HttpCookie cookie = new HttpCookie("EmpNameCookie");
            cookie.Expires = DateTime.Now.AddDays(-1);
            Response.Cookies.Add(cookie);
        }
    }

    // Display Summary
    pnlSummary.Visible = true;
    lblMessage.ForeColor = System.Drawing.Color.Black;
    lblMessage.Text = $"<div style='font-size:16px; margin-bottom:10px;'>✔️ <b>Leave Application Submitted</b></div>" +
        $"<b>Employee:</b> {txtEmployeeName.Text}<br/>" +
        $"<b>Date:</b> {lblLeaveDate.Text}<br/>" +
        $"<b>Leave Type:</b> {ddlLeaveType.SelectedValue}<br/>" +
        $"<b>Reason:</b> {(string.IsNullOrWhiteSpace(txtReason.Text) ? "N/A" : txtReason.Text)}<br/>" +
        $"<b>Remember Name:</b> {(chkRemember.Checked ? "Checked" : "Unchecked")}";
}
</script>
</head>
<body>
<form id="form1" runat="server">
<div class="dashboard-card">

    <!-- VIEW 1: CALENDAR SELECTION -->
    <asp:Panel ID="pnlCalendar" runat="server">
        <div class="header-banner">
            <h2>Academic Calendar Portal</h2>
        </div>
        <div class="calendar-wrapper">
            <asp:Calendar ID="calLeaveDate" runat="server" CssClass="calendar-style"
                OnSelectionChanged="calLeaveDate_SelectionChanged"
                NextPrevFormat="ShortMonth" TitleStyle-BackColor="#000000"
                TitleStyle-ForeColor="#ffffff" SelectedDayStyle-BackColor="#000000" SelectedDayStyle-ForeColor="#ffffff"
                DayStyle-ForeColor="#000000" OtherMonthDayStyle-ForeColor="#777777">
            </asp:Calendar>
            <br />
            <asp:Label ID="lblSelectedDate" runat="server"></asp:Label>
            <br /><br />
            <asp:Button ID="btnApplyLeave" runat="server" Text="Proceed to Application →"
                CssClass="btn-action" OnClick="btnApplyLeave_Click" />
        </div>
    </asp:Panel>

    <!-- VIEW 2: SPLIT-PANEL LEAVE FORM & SUMMARY -->
    <asp:Panel ID="pnlForm" runat="server" Visible="false">
        <div class="header-banner">
            <h2>Leave Application Dashboard</h2>
        </div>
        
        <div class="split-grid">
            <!-- Left Side: Inputs -->
            <div class="form-column">
                <div class="form-group">
                    <label>Employee Name</label>
                    <asp:TextBox ID="txtEmployeeName" runat="server" CssClass="input-control" placeholder="Enter full name"></asp:TextBox>
                </div>

                <div class="form-group">
                    <label>Selected Leave Date</label>
                    <span class="date-badge"><asp:Label ID="lblLeaveDate" runat="server"></asp:Label></span>
                </div>

                <div class="form-group">
                    <label>Leave Category</label>
                    <asp:DropDownList ID="ddlLeaveType" runat="server" CssClass="input-control">
                        <asp:ListItem Value="">-- Select Leave Type --</asp:ListItem>
                        <asp:ListItem Value="Casual Leave">Casual Leave</asp:ListItem>
                        <asp:ListItem Value="Sick Leave">Sick Leave</asp:ListItem>
                        <asp:ListItem Value="Earned Leave">Earned Leave</asp:ListItem>
                    </asp:DropDownList>
                </div>

                <div class="form-group">
                    <label>Reason / Remarks</label>
                    <asp:TextBox ID="txtReason" runat="server" TextMode="MultiLine" Rows="3" CssClass="input-control" placeholder="State reason..."></asp:TextBox>
                </div>

                <div class="checkbox-container">
                    <asp:CheckBox ID="chkRemember" runat="server" Text=" Save name to cookie" />
                </div>

                <br />
                <asp:Button ID="btnSubmit" runat="server" Text="Submit Application" CssClass="btn-action" OnClick="btnSubmit_Click" />
            </div>

            <!-- Right Side: Confirmation / Result Output -->
            <div class="summary-column">
                <asp:Panel ID="pnlSummary" runat="server" Visible="false" CssClass="success-panel">
                    <asp:Label ID="lblMessage" runat="server"></asp:Label>
                </asp:Panel>
            </div>
        </div>
    </asp:Panel>

</div>
</form>
</body>
</html>