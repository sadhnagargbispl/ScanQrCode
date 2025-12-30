using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Data;
using System.Security.Cryptography;
using System.Xml.Linq;
using System.Web.UI;
using System.Web;

public partial class SaveScanImage : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        string qr = Request.Form["qr_data"];

        if (string.IsNullOrWhiteSpace(qr))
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
                // 1️⃣ Check QR exists and unused
                //string checkQry = @"SELECT Is_Used 
                //            FROM QRCodeScanLog 
                //            WHERE QRValue = @QRValue";

                //SqlCommand checkCmd = new SqlCommand(checkQry, con);
                //checkCmd.Parameters.AddWithValue("@QRValue", qr);

                //object result = checkCmd.ExecuteScalar();

                //if (result == null)
                //{
                //    // QR not found in table
                //    WriteResponse("Invalid QR Code");
                //    return;
                //}

                //if (result.ToString() == "Y")
                //{
                //    // Already used
                //    WriteResponse("Already Scanned");
                //    return;
                //}
                string checkQry = @"SELECT Is_Used
                    FROM QRCodeScanLog
                    WHERE QRValue = @QRValue";

                SqlParameter[] prms =
                {
    new SqlParameter("@QRValue", SqlDbType.VarChar, 50) { Value = qr.Trim() }
};

                DataSet ds = SqlHelper.ExecuteDataset(
                                conStr,
                                CommandType.Text,
                                checkQry,
                                prms
                            );

                if (ds == null || ds.Tables.Count == 0 || ds.Tables[0].Rows.Count == 0)
                {
                    // ❌ QR table me hi nahi hai
                    WriteResponse("Invalid QR Code");
                    return;
                }

                // ✔ QR exists
                string isUsed = ds.Tables[0].Rows[0]["Is_Used"].ToString();

                if (isUsed == "Y")
                {
                    // ⚠ Already used
                    WriteResponse("Already Scanned");
                    return;
                }
                // 2️⃣ Update only if unused
                string updateQry = @"UPDATE QRCodeScanLog
                             SET Is_Used = 'Y',
                                 Is_UsedDate = GETDATE()
                             WHERE QRValue = @QRValue
                               AND Is_Used = 'N'";

                SqlCommand updateCmd = new SqlCommand(updateQry, con);
                updateCmd.Parameters.AddWithValue("@QRValue", qr);

                int rows = updateCmd.ExecuteNonQuery();

                if (rows > 0)
                    WriteResponse("QR Saved Successfully");
                else
                    WriteResponse("Already Scanned");
            }
            catch (Exception)
            {
                //WriteResponse("Error Occurred");
            }
        }
        //string qr = Request.Form["qr_data"];

        //if (string.IsNullOrEmpty(qr))
        //{
        //    WriteResponse("Incorrect QR Code");
        //    return;
        //}

        //string conStr = ConfigurationManager.ConnectionStrings["ConStr"].ConnectionString;

        //using (SqlConnection con = new SqlConnection(conStr))
        //{
        //    con.Open();
        //    try
        //    {
        //        DataTable dtData = new DataTable();
        //        string qry = "select * from QRCodeScanLog where QRValue = '" + qr + "'";
        //        dtData = new DataTable();
        //        dtData = SqlHelper.ExecuteDataset(conStr, CommandType.Text, qry).Tables[0];
        //        if (dtData.Rows.Count == 0)
        //        {
        //            WriteResponse("Invalid Qrcode.!");
        //        }
        //        else
        //        {
        //            SqlCommand cmd = new SqlCommand("Update QRCodeScanLog SET Is_UsedDate = getdate(),Is_Used = 'Y' where QRValue = '" + qr + "' AND Is_Used = 'N' ", con);
        //            cmd.ExecuteNonQuery();
        //            WriteResponse("QR Saved Successfully");
        //        }

        //    }
        //    catch (SqlException ex)
        //    {
        //        // 🔴 Duplicate key error
        //        if (ex.Number == 2627 || ex.Number == 2601)
        //        {
        //            WriteResponse("Already Scanned");
        //        }
        //        else
        //        {
        //            WriteResponse("Error Occurred");
        //        }
        //    }
        //}
    }
    private void WriteResponse(string msg)
    {
        Response.Clear();
        Response.ContentType = "text/plain";
        Response.Write(msg);
        Response.Flush();
        HttpContext.Current.ApplicationInstance.CompleteRequest();
    }
    //private void WriteResponse(string msg)
    //{
    //    Response.Clear();
    //    Response.ContentType = "text/plain";
    //    Response.Write(msg);
    //    Response.End();
    //}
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
