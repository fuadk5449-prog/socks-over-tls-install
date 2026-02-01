# SOCKS5 over TLS Installer

این مخزن شامل یک اسکریپت **interactive** برای نصب و مدیریت سرور **SOCKS5 over TLS** روی Ubuntu است.

ویژگی‌ها:
- نصب مستقیم و مرحله به مرحله (interactive)
- TLS واقعی با Let’s Encrypt
- احراز هویت با Username / Password
- منوی مدیریت شامل:
  - Install
  - Status
  - Uninstall
  - Exit
- مناسب اندروید و ویندوز

---

## نصب و اجرا

روی سرور Ubuntu (root یا sudo) دستور زیر را اجرا کنید:

```bash
bash <(curl -Ls https://raw.githubusercontent.com/fuadk5449-prog/socks-over-tls-install/refs/heads/main/install.sh)


سپس مراحل interactive را دنبال کنید:
انتخاب دامنه (Domain)
انتخاب پورت (پیش‌فرض: 443)
تعریف یوزرنیم و پسورد SOCKS
تأیید نهایی و نصب

استفاده در اندروید
اپلیکیشن‌های پیشنهادی:
SocksDroid
Postern
Shadowrocket

نکات مهم
پورت TLS (پیش‌فرض 443) باید روی سرور آزاد باشد
دامنه باید به IP سرور اشاره کند
فقط Ubuntu پشتیبانی می‌شود
دستور curl | bash را باید با root اجرا کنی
