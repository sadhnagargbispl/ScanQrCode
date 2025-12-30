<%@ Page Language="C#" AutoEventWireup="true" CodeFile="ScanQrcode.aspx.cs" Inherits="ScanQrcode" %>

<%--<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Test.aspx.cs" Inherits="Test" %>--%>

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

                <div class="scan-wrapper">
                    <div id="scan-result" class="scan-box waiting">
                        <span class="icon">⏳</span>
                        <span class="text">Waiting for scan...</span>
                    </div>
                </div>

                <asp:TextBox
                    ID="TxtQRValue"
                    runat="server"
                    ClientIDMode="Static"
                    CssClass="form-control"
                    Style="width: 100%; font-size: 18px; text-align: center; margin-bottom: 10px;"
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
    
    <%--<script>
        let html5QrcodeScanner;

        function onScanSuccess(decodedText) {

            document.getElementById("TxtQRValue").value = decodedText;

            const resultBox = document.getElementById("scan-result");
            const tick = document.getElementById("tick");
            const loader = document.getElementById("loader");
            const beep = document.getElementById("beep");

            resultBox.className = "";
            tick.style.display = "none";

            beep.play();
            loader.style.display = "block";

            fetch("SaveScanImage.aspx", {
                method: "POST",
                headers: { "Content-Type": "application/x-www-form-urlencoded" },
                body: "qr_data=" + encodeURIComponent(decodedText)
            })
                .then(r => r.text())
                .then(msg => {

                    loader.style.display = "none";

                    // 🔁 Backend → UI mapping
                    switch (msg.trim()) {

                        case "QR Saved Successfully":
                            resultBox.classList.add("success");
                            resultBox.innerHTML = "✅ QR Scan Successful";
                            tick.style.display = "block";
                            break;

                        case "Already Scanned":
                            resultBox.classList.add("duplicate");
                            resultBox.innerHTML = "⚠ Already Scanned";
                            break;

                        case "Invalid QR Code":
                            resultBox.classList.add("duplicate");
                            resultBox.innerHTML = "❌ Invalid QR Code";
                            break;

                        case "Incorrect QR Code":
                            resultBox.classList.add("duplicate");
                            resultBox.innerHTML = "❌ Incorrect QR Code";
                            break;

                        default:
                            resultBox.classList.add("duplicate");
                            resultBox.innerHTML = "❌ Error Occurred";
                            break;
                    }
                });

            html5QrcodeScanner.clear();
            document.getElementById("newScanBtn").style.display = "block";
        }

        function onScanFailure(error) { }

        function startNewScan() {

            document.getElementById("scan-result").innerText = "Waiting for scan...";
            document.getElementById("scan-result").className = "";
            document.getElementById("tick").style.display = "none";
            document.getElementById("loader").style.display = "none";
            document.getElementById("newScanBtn").style.display = "none";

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
        function setScanStatus(type, message) {
            const box = document.getElementById("scan-result");
            let icon = "⏳";

            if (type === "scanning") icon = "🔍";
            if (type === "success") icon = "✔";
            if (type === "error") icon = "✖";

            box.className = "scan-box " + type;
            box.innerHTML = `<span class="icon">${icon}</span><span class="text">${message}</span>`;
        }

        window.onload = startNewScan;
    </script>--%>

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
                .then(msg => {

                    loader.style.display = "none";

                    // 🔁 Backend → UI mapping
                    switch (msg.trim()) {

                        case "QR Saved Successfully":
                            resultBox.classList.add("success");
                            resultBox.innerHTML = "✅ QR Scan Successful";
                            tick.style.display = "block";
                            break;

                        case "Already Scanned":
                            resultBox.classList.add("duplicate");
                            resultBox.innerHTML = "⚠ Already Scanned";
                            break;

                        case "Invalid QR Code":
                            resultBox.classList.add("duplicate");
                            resultBox.innerHTML = "❌ Invalid QR Code";
                            break;

                        case "Incorrect QR Code":
                            resultBox.classList.add("duplicate");
                            resultBox.innerHTML = "❌ Incorrect QR Code";
                            break;

                        default:
                            resultBox.classList.add("duplicate");
                            resultBox.innerHTML = "❌ Error Occurred";
                            break;
                    }
                //.then(data => {

                //    loader.style.display = "none";
                //    resultBox.innerText = data;

                //    if (data.includes("Already") || data.includes("Incorrect")) {
                //        resultBox.classList.add("duplicate");
                //        resultBox.innerHTML = "⚠ Duplicate Entry<br>" + data;
                //    }
                //    else {
                //        resultBox.classList.add("success");
                //        tick.style.display = "block";
                //    }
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
