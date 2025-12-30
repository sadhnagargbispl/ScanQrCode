<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Test.aspx.cs" Inherits="Test" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>QR Code Scanner</title>
    <meta name="viewport" content="width=device-width, initial-scale=1" />

    <script src="https://unpkg.com/html5-qrcode"></script>

    <style>
        body {
            margin: 0;
            background: #f3f6fb;
            font-family: Arial, Helvetica, sans-serif;
        }

        .wrapper {
            max-width: 750px;
            margin: auto;
            padding: 14px;
        }

        .card {
            background: #fff;
            border-radius: 12px;
            padding: 18px;
            box-shadow: 0 4px 12px rgba(0,0,0,.08);
        }

        #reader {
            width: 100%;
            max-width: 550px;
            height: 420px;
            margin: 18px auto;
        }

        @media (max-width:768px) {
            #reader {
                height: 65vh;
            }
        }

        h2 {
            text-align: center;
            margin-top: 0;
        }

        .scan-box {
            margin-top: 10px;
            padding: 12px 16px;
            border: 2px dashed #4CAF50;
            background: #f6fff6;
            color: #2e7d32;
            font-size: 20px;
            font-weight: bold;
            border-radius: 8px;
            text-align: center;
            word-break: break-word;
        }

            .scan-box.success {
                border-style: solid;
                background: #e8f5e9;
            }

            .scan-box.duplicate {
                border-color: red;
                background: #ffebee;
                color: #b71c1c;
            }

        .new-scan-link {
            display: none;
            margin-top: 10px;
            text-align: center;
            color: #1976d2;
            font-weight: bold;
            cursor: pointer;
            font-size: 18px;
            text-decoration: underline;
        }

        .loader {
            display: none;
            text-align: center;
            margin-top: 10px;
            font-size: 18px;
        }

            .loader span {
                display: inline-block;
                width: 10px;
                height: 10px;
                margin: 3px;
                border-radius: 50%;
                background: #1976d2;
                animation: bounce 1s infinite;
            }

        @keyframes bounce {
            0% {
                transform: translateY(0)
            }

            50% {
                transform: translateY(-8px)
            }

            100% {
                transform: translateY(0)
            }
        }

        .tick {
            font-size: 60px;
            color: #2e7d32;
            display: none;
            text-align: center;
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">
        <div class="wrapper">
            <div class="card">

                <h2>Scan QR Code</h2>

                <div id="scan-result" class="scan-box">
                    Waiting for scan...
                </div>
                <asp:TextBox
                    ID="TxtQRValue"
                    runat="server"
                    ClientIDMode="Static"
                    CssClass="form-control"
                    Style="width: 100%; font-size: 18px; text-align: center; margin-bottom: 10px; display: none;"
                    ReadOnly="true"
                    Placeholder="Scanned QR value will appear here">
                </asp:TextBox>

                <div class="tick" id="tick">✔</div>

                <div class="loader" id="loader">
                    Processing
                <span></span><span></span><span></span>
                </div>

                <div id="newScanBtn" class="new-scan-link" onclick="startNewScan()">
                    New Scan
                </div>

                <div id="reader"></div>

                <audio id="beep">
                    <source src="https://actions.google.com/sounds/v1/alarms/beep_short.ogg" />
                </audio>

            </div>
        </div>
    </form>

    <script>
        let html5QrcodeScanner;
        function onScanSuccess(decodedText) {

            // ✅ QR value TextBox me fetch
            document.getElementById("TxtQRValue").value = decodedText;

            const resultBox = document.getElementById("scan-result");
            const tick = document.getElementById("tick");
            const loader = document.getElementById("loader");
            const beep = document.getElementById("beep");

            resultBox.classList.remove("success", "duplicate");
            tick.style.display = "none";

            beep.play();
            loader.style.display = "block";

            fetch("SaveScanImage.aspx", {
                method: "POST",
                headers: { "Content-Type": "application/x-www-form-urlencoded" },
                body: "qr_data=" + encodeURIComponent(decodedText)
            })
                .then(r => r.text())
                .then(data => {

                    loader.style.display = "none";
                    resultBox.innerText = data;

                    if (data.includes("Already") || data.includes("Incorrect")) {
                        resultBox.classList.add("duplicate");
                        resultBox.innerHTML = "⚠ Duplicate Entry<br>" + data;
                    } else {
                        resultBox.classList.add("success");
                        tick.style.display = "block";
                    }
                });

            html5QrcodeScanner.clear();
            document.getElementById("newScanBtn").style.display = "block";
        }

        //function onScanSuccess(decodedText) {

        //    const resultBox = document.getElementById("scan-result");
        //    const tick = document.getElementById("tick");
        //    const loader = document.getElementById("loader");
        //    const beep = document.getElementById("beep");

        //    resultBox.classList.remove("success", "duplicate");
        //    tick.style.display = "none";

        //    beep.play();
        //    loader.style.display = "block";

        //    fetch("SaveScanImage.aspx", {
        //        method: "POST",
        //        headers: { "Content-Type": "application/x-www-form-urlencoded" },
        //        body: "qr_data=" + encodeURIComponent(decodedText)
        //    })
        //        .then(r => r.text())
        //        .then(data => {

        //            loader.style.display = "none";
        //            resultBox.innerText = data;

        //            if (data.includes("Already") || data.includes("Incorrect")) {
        //                resultBox.classList.add("duplicate");
        //                resultBox.innerHTML = "⚠ Duplicate Entry<br>" + data;
        //            } else {
        //                resultBox.classList.add("success");
        //                tick.style.display = "block";
        //            }
        //        });

        //    html5QrcodeScanner.clear();
        //    document.getElementById("newScanBtn").style.display = "block";
        //}

        function onScanFailure(error) { }
        function startNewScan() {

            document.getElementById("scan-result").innerText = "Waiting for scan...";
            document.getElementById("scan-result").classList.remove("success", "duplicate");
            document.getElementById("tick").style.display = "none";
            document.getElementById("loader").style.display = "none";
            document.getElementById("newScanBtn").style.display = "none";

            // ✅ Clear TextBox
            document.getElementById("TxtQRValue").value = "";

            html5QrcodeScanner = new Html5QrcodeScanner(
                "reader",
                {
                    fps: 10,
                    qrbox: (w, h) => ({ width: w * 0.9, height: h * 0.45 })
                },
                false
            );

            html5QrcodeScanner.render(onScanSuccess, onScanFailure);
        }

        //function startNewScan() {

        //    document.getElementById("scan-result").innerText = "Waiting for scan...";
        //    document.getElementById("scan-result").classList.remove("success", "duplicate");
        //    document.getElementById("tick").style.display = "none";
        //    document.getElementById("loader").style.display = "none";
        //    document.getElementById("newScanBtn").style.display = "none";

        //    html5QrcodeScanner = new Html5QrcodeScanner(
        //        "reader",
        //        {
        //            fps: 10,
        //            qrbox: (w, h) => ({ width: w * 0.9, height: h * 0.45 })
        //        },
        //        false
        //    );

        //    html5QrcodeScanner.render(onScanSuccess, onScanFailure);
        //}

        window.onload = startNewScan;
    </script>

</body>
</html>

<%--<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Test.aspx.cs" Inherits="Test" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="form1" runat="server">--%>
<%-- <asp:TextBox ID="TxtImageValue" runat="server"
    TextMode="MultiLine"
    Rows="3"
    Width="100%"
    ReadOnly="true"
    Placeholder="Captured image value">
</asp:TextBox>

<br /><br />

<div style="width:320px; border:1px solid #ccc; padding:5px;">
    <video id="video" width="320" height="240" autoplay playsinline></video>
</div>

<canvas id="canvas" width="320" height="240" style="display:none;"></canvas>

<br />

<img id="imgPreview" width="320"
     style="display:none; border:1px solid green;" />

<br /><br />

<button type="button" onclick="startKYC()">Start Video KYC</button>
<button type="button" onclick="captureKYC()">Capture</button>--%>
<%--        <asp:TextBox ID="TxtQRValue" runat="server"
    Width="400px"
    ReadOnly="true"
    Placeholder="QR code value will appear here">
</asp:TextBox>

<br /><br />

<video id="video" width="320" height="240" autoplay playsinline></video>
<canvas id="canvas" width="320" height="240" style="display:none;"></canvas>

<br /><br />

<button type="button" onclick="startQR()">Start QR Scan</button>
<button type="button" onclick="stopQR()">Stop</button>

    </form>
</body>--%>
<%--    <script src="https://unpkg.com/jsqr/dist/jsQR.js"></script>
    <script>
        let video = document.getElementById("video");
        let canvas = document.getElementById("canvas");
        let ctx = canvas.getContext("2d");
        let scanning = false;
        let stream = null;

        function startQR() {
            navigator.mediaDevices.getUserMedia({
                video: { facingMode: "environment" } // rear camera
            })
                .then(s => {
                    stream = s;
                    video.srcObject = s;
                    video.play();
                    scanning = true;
                    scanLoop();
                })
                .catch(() => alert("Camera permission denied"));
        }

        function scanLoop() {
            if (!scanning) return;

            ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
            let imageData = ctx.getImageData(0, 0, canvas.width, canvas.height);

            let code = jsQR(imageData.data, imageData.width, imageData.height);

            if (code) {
                // ✅ QR CODE VALUE
                document.getElementById("<%= TxtQRValue.ClientID %>").value = code.data;

                stopQR(); // auto stop after scan
            }

            requestAnimationFrame(scanLoop);
        }

        function stopQR() {
            scanning = false;
            if (stream) {
                stream.getTracks().forEach(t => t.stop());
            }
        }
    </script>--%>

<%--<script>
    let video = document.getElementById("video");
    let canvas = document.getElementById("canvas");
    let ctx = canvas.getContext("2d");

    // START VIDEO KYC (camera ON)
    function startKYC() {
        navigator.mediaDevices.getUserMedia({
            video: { facingMode: "user" }, // front camera
            audio: false
        })
            .then(stream => {
                video.srcObject = stream;
                video.play();
            })
            .catch(() => {
                alert("Camera access denied");
            });
    }

    // CAPTURE IMAGE (NO PAGE MOVE)
    function captureKYC() {
        ctx.drawImage(video, 0, 0, canvas.width, canvas.height);

        // IMAGE VALUE (Base64)
        let imageValue = canvas.toDataURL("image/png");

        // SET VALUE IN TEXTBOX
        document.getElementById("<%= TxtImageValue.ClientID %>").value = imageValue;

        // SHOW PREVIEW (like video KYC)
        let img = document.getElementById("imgPreview");
        img.src = imageValue;
        img.style.display = "block";
    }
</script>--%>

<%--


</html>--%>
