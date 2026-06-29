# 🌟 Raah-e-Afsha — Backend Setup (Windows ke liye)

**Bismillah!** Ye aapke project ki pehli sehat-mand buniyaad (foundation) hai.
Is me abhi 2 cheezein hain jo asal me chalti hain:

1. **Database** (PostgreSQL) — jahan bachon ka data save hoga
2. **Backend** (FastAPI) — jo app aur database ke darmiyan baat karega

> AI wali bhaari cheezein (Ollama, Whisper, etc.) abhi NAHI hain.
> Pehle ye chhoti cheez chalayein, dekhein ke kaam kar rahi hai, phir aage barhenge.

---

## ✅ Aap ko kya install karna hai? (sirf ek cheez)

Aap ko **Docker Desktop** install karna hai. Ye ek aisa program hai jo
database aur backend dono ko khud chala leta hai — aap ko Python ya
PostgreSQL alag se install nahi karna parega. (Beginner ke liye sab se aasan)

### Docker Desktop install karne ka tareeqa:

1. Is link par jayein: **https://www.docker.com/products/docker-desktop/**
2. "Download for Windows" par click karein
3. Jo file download ho (`Docker Desktop Installer.exe`) usay chalayein
4. Install ke baad computer **restart** karein
5. Docker Desktop kholein aur thori der intezar karein jab tak neeche
   "Engine running" (hara nishan) na aa jaye

> Note: Docker Desktop ke liye Windows me "WSL 2" chahiye hota hai.
> Agar installer khud isay enable karne ko kahe to "Yes / OK" karte jayein.

---

## ▶️ Project kaise chalayein? (3 aasan qadam)

1. Is poore folder (`raah-e-afsha`) ko apne computer me kisi jagah rakh dein,
   masalan `C:\Users\AapkaNaam\raah-e-afsha`

2. **PowerShell** kholein:
   - Start menu me "PowerShell" likh kar kholein
   - Phir is folder me jane ke liye ye command likhein (apna path daalein):
     ```
     cd C:\Users\AapkaNaam\raah-e-afsha
     ```

3. Ye ek command likh kar Enter dabayein:
   ```
   docker compose up --build
   ```

   Pehli baar thora waqt lagega (files download hongi). Sabar karein.
   Jab "Application startup complete" jaisa likha aa jaye to samajh lein chal gaya!

---

## 🎉 Kaise dekhein ke kaam kar raha hai?

Apna browser (Chrome/Edge) kholein aur ye address likhein:

```
http://localhost:8000/docs
```

Aap ko ek khoobsurat sa page nazar aayega jahan aapki saari API hain.
Wahan aap khud test kar sakte hain:

- **GET /** → "Bismillah! Raah-e-Afsha backend chal raha hai."
- **GET /health** → batayega database connect hua ya nahi
- **POST /students** → ek naya bacha add karein (try karein!)
- **GET /students** → jo bachay add kiye wo nazar aayenge
- **GET /lessons** → Noorani Qaida ke saare 59 sabaq ki list
- **GET /lessons?type=quiz** → sirf quiz wale sabaq (new / revision / quiz)
- **GET /lessons/NQ-01** → ek sabaq ki poori tafseel (content, quiz, homework, parent note sab)

> 🎓 Khush khabri: aap ka **poora Noorani Qaida curriculum (59 sabaq)** pehle se
> database me load ho jata hai jab app chalti hai. Aap ko kuch nahi karna parta!

---

## ⏹️ Band kaise karein?

- PowerShell me `Ctrl + C` dabayein
- Ya poori tarah saaf karne ke liye:
  ```
  docker compose down
  ```

---

## 📂 Project me kya kya hai?

```
raah-e-afsha/
├── docker-compose.yml      <- sab kuch chalane wali file
├── README.md               <- ye file
├── database/
│   └── schema.sql          <- saari database tables
└── backend/
    ├── Dockerfile
    ├── requirements.txt
    ├── data/
    │   └── curriculum_noorani_qaida.csv  <- 59 sabaq ka curriculum
    └── app/
        ├── main.py         <- app ka shuruaati point
        ├── database.py     <- database connection
        ├── load_curriculum.py  <- CSV ko database me daalta hai
        └── routers/
            ├── students.py <- bachon ki API
            └── lessons.py  <- sabaq (curriculum) ki API
```

---

## 🚶 Aage kya? (Agla marhala)

Jab ye chal jaye aur aap khush ho jayein, to mujhe bata dein.
Phir hum ye add karenge — ek-ek karke, taake aasaani rahe:

1. ✅ ~~Lessons (curriculum) ki API~~ — **ho gaya!**
2. Duas aur Hadith ki API (jaise lessons ki hai)
3. Ollama + LLaMA (AI ka dimaag) — local par
4. Whisper (awaaz pehchanna)
5. Flutter app (jo bacha dekhega)

**Yaad rahe:** ye ek lamba safar hai (marathon), ek din ki daud nahi.
Hum aaram aaram se, ek qadam ek qadam karke banayenge. InshaAllah. 🤲
