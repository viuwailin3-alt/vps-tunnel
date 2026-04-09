# Deploying 3x-ui on alwaysdata.com (No Root / No Sudo)

## ပြဿနာ
alwaysdata.com က sudo / root permission မပေးဘူး။  
3x-ui က default အနေနဲ့ `/etc/x-ui` (database) နဲ့ `/var/log/x-ui` (logs) ကို write လုပ်ဖို့ ကြိုးစားတာကြောင့် permission denied ဖြစ်တယ်။

## ဖြေရှင်းနည်း
Environment variables တွေ set ပြီး user home directory (`~/x-ui/`) ကို သုံးတယ်။

---

## Step 1 — alwaysdata admin မှာ Site ဖန်တီးပါ

1. https://admin.alwaysdata.com သွားပါ
2. **Sites → Add a site** နှိပ်ပါ
3. Type: **Custom (user program)** ရွေးပါ
4. Command: (Step 4 ပြီးမှ ဖြည့်မယ်)
5. **Save** နှိပ်ပြီး assigned **PORT** number ကို မှတ်ထားပါ

---

## Step 2 — SSH နဲ့ login ဝင်ပါ

```bash
ssh youruser@ssh-youruser.alwaysdata.net
```

---

## Step 3 — Repository clone လုပ်ပါ

```bash
cd ~
git clone https://github.com/MHSanaei/3x-ui.git
cd 3x-ui
```

---

## Step 4 — Build လုပ်ပါ (Go compile)

```bash
chmod +x build-noroot.sh
bash build-noroot.sh
```

> Go မရှိရင် script က အလိုအလျောက် `~/go-sdk` ထဲ download လုပ်ပေးတယ်။

Build ပြီးရင် `x-ui` binary တစ်ခု ဖြစ်လာမယ်။

---

## Step 5 — alwaysdata Site command ပြင်ပါ

admin panel > Sites > Edit မှာ:

```
Command: PORT=<your_assigned_port> bash /home/youruser/3x-ui/start-noroot.sh
```

`<your_assigned_port>` ကို Step 1 မှာ alwaysdata ပေးလိုက်တဲ့ port နဲ့ အစားထိုးပါ။

---

## Step 6 — Start (ဒါမှမဟုတ် SSH ကနေ test)

SSH session မှာ test run:

```bash
cd ~/3x-ui
export PORT=<your_assigned_port>
bash start-noroot.sh
```

---

## Default Login

| Item     | Value      |
|----------|-----------|
| Username | `admin`   |
| Password | `admin`   |
| Panel    | `http://yoursite.alwaysdata.net/` |

**⚠️ Login ဝင်ပြီးချင်းချင်း username/password ပြောင်းပါ!**

---

## Password / Port ပြောင်းချင်ရင်

```bash
cd ~/3x-ui
./x-ui setting -username mynewuser -password mysecurepassword
./x-ui setting -port 8888
```

---

## ဖိုင် structure (root မလိုဘဲ)

```
~/x-ui/
├── db/          ← database (x-ui.db)
├── logs/        ← log files
└── bin/         ← xray binary + geoip.dat + geosite.dat
```

---

## ⚠️ Xray Inbound Ports

Root မပါဘဲ **1024 အောက် port** (80, 443 etc.) တွေကို Xray inbound အနေနဲ့ bind လုပ်**မရဘူး**။  
Inbound တွေ ထည့်ရင် port **1025 နှင့်အထက်** (ဥပမာ `10443`, `20080`) ကိုသာ သုံးပါ။

alwaysdata က port ကို external ပေါ်မှာ 443/80 အဖြစ် reverse proxy လုပ်ပေးတာကြောင့် panel သည် HTTPS ကတစ်ဆင့် access ရနိုင်မယ်။
