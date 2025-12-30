using System;
using System.Data.SqlClient;
using System.Configuration;

public partial class SaveScanImage : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        string qr = Request.Form["qr_data"];

        if (string.IsNullOrEmpty(qr))
        {
            WriteResponse("Incorrect QR Code");
            return;
        }

        string conStr = ConfigurationManager.ConnectionStrings["ConStr"].ConnectionString;

        using (SqlConnection con = new SqlConnection(conStr))
        {
            con.Open();

            try
            {
                SqlCommand cmd = new SqlCommand(
                    "INSERT INTO QRCodeScanLog(QRValue, ScanDate) VALUES(@QR, GETDATE())", con);

                cmd.Parameters.AddWithValue("@QR", qr);
                cmd.ExecuteNonQuery();

                WriteResponse("QR Saved Successfully");
            }
            catch (SqlException ex)
            {
                // 🔴 Duplicate key error
                if (ex.Number == 2627 || ex.Number == 2601)
                {
                    WriteResponse("Already Scanned");
                }
                else
                {
                    WriteResponse("Error Occurred");
                }
            }
        }
    }

    private void WriteResponse(string msg)
    {
        Response.Clear();
        Response.ContentType = "text/plain";
        Response.Write(msg);
        Response.End();
    }
}



//using System;
//using System.IO;
//using System.Web.Script.Serialization;

//public partial class SaveScanImage : System.Web.UI.Page
//{
//    protected void Page_Load(object sender, EventArgs e)
//    {
//        string qr = Request.Form["qr_data"];

//        if (string.IsNullOrEmpty(qr))
//        {
//            Response.Write("Incorrect QR Code");
//            Response.End();
//            return;
//        }

//        // 🔹 Example logic (replace with DB logic)
//        if (qr == "DUPLICATE")
//        {
//            Response.Write("Already Scanned");
//        }
//        else
//        {
//            Response.Write("QR Saved Successfully");
//        }

//        Response.End();
//    }
//    //protected void Page_Load(object sender, EventArgs e)
//    //{
//    //    // Read JSON
//    //    //string json = new StreamReader(Request.InputStream).ReadToEnd();

//    //    //var serializer = new JavaScriptSerializer();
//    //    //dynamic data = serializer.Deserialize<dynamic>(json);

//    //    //// Get Base64
//    //    //string base64 = data["image"];
//    //    //base64 = base64.Replace("data:image/png;base64,", "");

//    //    //byte[] bytes = Convert.FromBase64String(base64);

//    //    //// Folder
//    //    //string folderPath = Server.MapPath("~/ScannedImages/");
//    //    //if (!Directory.Exists(folderPath))
//    //    //    Directory.CreateDirectory(folderPath);

//    //    //// ✅ FILE NAME CLIENT SE LO
//    //    //string fileName = data["name"];   // <-- CHANGE HERE

//    //    //string fullPath = Path.Combine(folderPath, fileName);

//    //    //// Save file
//    //    //File.WriteAllBytes(fullPath, bytes);

//    //    //// RETURN IMAGE PATH
//    //    //Response.Write("/ScannedImages/" + fileName);
//    //    //Response.End();
//    //    //// Read JSON
//    //    //string json = new StreamReader(Request.InputStream).ReadToEnd();

//    //    //var serializer = new JavaScriptSerializer();
//    //    //dynamic data = serializer.Deserialize<dynamic>(json);

//    //    //// Get Base64
//    //    //string base64 = data["image"];
//    //    //base64 = base64.Replace("data:image/png;base64,", "");

//    //    //byte[] bytes = Convert.FromBase64String(base64);

//    //    //// Folder
//    //    //string folderPath = Server.MapPath("~/ScannedImages/");
//    //    //if (!Directory.Exists(folderPath))
//    //    //    Directory.CreateDirectory(folderPath);

//    //    //// File name
//    //    //string fileName = "SCAN_" + DateTime.Now.Ticks + ".png";
//    //    //string fullPath = Path.Combine(folderPath, fileName);

//    //    //// Save file
//    //    //File.WriteAllBytes(fullPath, bytes);

//    //    //// RETURN IMAGE PATH
//    //    //Response.Write("/ScannedImages/" + fileName);
//    //    //Response.End();
//    //}
//}
