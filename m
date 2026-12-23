<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>نظام فحص التذاكر</title>
<script src="https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js"></script>
<style>
body{font-family:Arial;background:#f1f4f9;text-align:center;padding:20px}
.container{background:white;max-width:450px;margin:auto;padding:20px;border-radius:15px}
button{background:#1769aa;color:white;border:0;padding:14px 25px;border-radius:8px;font-size:18px}
#reader{width:100%;margin-top:20px}
#result{margin-top:20px;font-size:20px;font-weight:bold}
</style>
</head>
<body>
<div class="container">
<h2>نظام فحص التذاكر</h2>
<p>وجّه كاميرا الهاتف نحو رمز QR</p>
<button onclick="startScanner()">بدء الفحص</button>
<div id="reader"></div>
<div id="result">بانتظار الفحص</div>
</div>
<script>
const API_URL="https://script.google.com/macros/s/AKfycbwM81-7iQ3gGrgKZZHWTJbkr7f4pWPyhfOg6DIoTDAxVtGIeMbv7Ga5WtKApHuWay-CaQ/exec";
let scanner=null;
let busy=false;

function startScanner(){
if(scanner)return;
if(typeof Html5Qrcode==="undefined"){
document.getElementById("result").innerText="تعذر تحميل مكتبة QR";
return;
}
scanner=new Html5Qrcode("reader");
document.getElementById("result").innerText="جارٍ تشغيل الكاميرا...";
scanner.start(
{facingMode:"environment"},
{fps:10,qrbox:250},
function(token){
if(busy)return;
busy=true;
document.getElementById("result").innerText="جارٍ التحقق...";
scanner.stop().then(function(){
const script=document.createElement("script");
window.ticketVerifyCallback=function(response){
document.getElementById("result").innerText=
typeof response==="string"?response:JSON.stringify(response);
busy=false;
scanner.clear();
scanner=null;
};
script.src=API_URL+"?action=verify&token="+encodeURIComponent(token)+"&callback=ticketVerifyCallback&_="+Date.now();
script.onerror=function(){
document.getElementById("result").innerText="تعذر الاتصال بقاعدة البيانات";
busy=false;
scanner=null;
};
document.body.appendChild(script);
}).catch(function(error){
document.getElementById("result").innerText="خطأ في إيقاف الكاميرا: "+error;
busy=false;
scanner=null;
});
}
).catch(function(error){
document.getElementById("result").innerText="تعذر تشغيل الكاميرا: "+error;
scanner=null;
});
}
</script>
</body>
</html>
