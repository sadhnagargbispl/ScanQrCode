using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class Test : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        //string json = new StreamReader(Request.InputStream).ReadToEnd();
        //var data = new JavaScriptSerializer().Deserialize<dynamic>(json);

        //string base64 = data["img"].Replace("data:image/png;base64,", "");
        //byte[] bytes = Convert.FromBase64String(base64);

        //string folder = Server.MapPath("~/ScanImages/");
        //if (!Directory.Exists(folder))
        //    Directory.CreateDirectory(folder);

        //string fileName = "SCAN_" + DateTime.Now.Ticks + ".png";
        //string filePath = Path.Combine(folder, fileName);

        //File.WriteAllBytes(filePath, bytes);

        //// ✅ Return path for textbox
        //Response.Write("/ScanImages/" + fileName);
        //Response.End();
    }
}