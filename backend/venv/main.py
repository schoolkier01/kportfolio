from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, EmailStr
import smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText
import os
from dotenv import load_dotenv
import time

load_dotenv()

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

GMAIL_USER = os.getenv("GMAIL_USER")
GMAIL_APP_PASSWORD = os.getenv("GMAIL_APP_PASSWORD")


# ── Existing model ─────────────────────────────────────────────────────────────
class SupportRequest(BaseModel):
    to: str


# ── New model for contact form ─────────────────────────────────────────────────
class ContactRequest(BaseModel):
    name: str
    email: EmailStr
    message: str


@app.get("/")
def read_root():
    return {"message": "Hello from FastAPI!"}


# ── Existing route (unchanged) ─────────────────────────────────────────────────
@app.post("/send-support")
def send_support_email(request: SupportRequest):
    try:
        msg = MIMEMultipart("alternative")
        msg["Subject"] = "💳 Credit Pay — Transaction Receipt"
        msg["From"] = f"Credit Pay <{GMAIL_USER}>"
        msg["To"] = request.to

        ref = f"KS-{int(time.time())}"
        date_str = __import__('datetime').datetime.now().strftime("%B %d, %Y %I:%M %p")

        html = f"""
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
</head>
<body style="margin:0;padding:0;background:#0a0a0a;font-family:'Segoe UI',Arial,sans-serif;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background:#0a0a0a;padding:40px 0;">
    <tr>
      <td align="center">
        <table width="520" cellpadding="0" cellspacing="0"
               style="background:#0f0f0f;border-radius:16px;
                      border:1px solid #299FF1;overflow:hidden;">

          <!-- HEADER -->
          <tr>
            <td style="background:linear-gradient(135deg,#0d2a3e,#0a1628);
                        padding:32px 40px;text-align:center;">
              <div style="display:inline-block;background:#299FF1;
                          border-radius:50%;width:56px;height:56px;
                          line-height:56px;font-size:26px;margin-bottom:12px;">
                💳
              </div>
              <h1 style="color:#299FF1;margin:0;font-size:26px;
                          font-weight:700;letter-spacing:1px;">
                CREDIT PAY
              </h1>
              <p style="color:#ffffff60;margin:6px 0 0;font-size:13px;
                         letter-spacing:2px;">
                TRANSACTION RECEIPT
              </p>
            </td>
          </tr>

          <!-- STATUS BADGE -->
          <tr>
            <td style="padding:24px 40px 0;text-align:center;">
              <div style="display:inline-block;background:#1a0a0a;
                          border:1px solid #ff4d4d;border-radius:30px;
                          padding:8px 24px;">
                <span style="color:#ff4d4d;font-size:13px;font-weight:600;
                              letter-spacing:1px;">
                  ❌ &nbsp; TRANSACTION DECLINED
                </span>
              </div>
            </td>
          </tr>

          <!-- AMOUNT -->
          <tr>
            <td style="padding:20px 40px 0;text-align:center;">
              <p style="color:#ffffff40;font-size:12px;
                         letter-spacing:2px;margin:0;">
                AMOUNT CHARGED
              </p>
              <h2 style="color:#ffffff;font-size:48px;font-weight:800;
                          margin:6px 0;">
                ₱1,000<span style="font-size:24px;color:#299FF1;">.00</span>
              </h2>
            </td>
          </tr>

          <!-- DIVIDER -->
          <tr>
            <td style="padding:20px 40px;">
              <div style="height:1px;background:linear-gradient(
                to right,transparent,#299FF130,#299FF1,#299FF130,transparent);"></div>
            </td>
          </tr>

          <!-- DETAILS -->
          <tr>
            <td style="padding:0 40px 8px;">
              <table width="100%" cellpadding="0" cellspacing="0">
                <tr>
                  <td style="padding:10px 0;border-bottom:1px solid #ffffff10;">
                    <span style="color:#ffffff50;font-size:12px;">REFERENCE NO.</span><br/>
                    <span style="color:#fff;font-size:14px;font-weight:600;">
                      {ref}
                    </span>
                  </td>
                  <td style="padding:10px 0;border-bottom:1px solid #ffffff10;text-align:right;">
                    <span style="color:#ffffff50;font-size:12px;">DATE & TIME</span><br/>
                    <span style="color:#fff;font-size:14px;font-weight:600;">
                      {date_str}
                    </span>
                  </td>
                </tr>
                <tr>
                  <td style="padding:10px 0;border-bottom:1px solid #ffffff10;">
                    <span style="color:#ffffff50;font-size:12px;">MERCHANT</span><br/>
                    <span style="color:#299FF1;font-size:14px;font-weight:600;">
                      Kier Studious
                    </span>
                  </td>
                  <td style="padding:10px 0;border-bottom:1px solid #ffffff10;text-align:right;">
                    <span style="color:#ffffff50;font-size:12px;">PAYMENT METHOD</span><br/>
                    <span style="color:#fff;font-size:14px;font-weight:600;">
                      •••• •••• •••• 4269
                    </span>
                  </td>
                </tr>
                <tr>
                  <td colspan="2" style="padding:10px 0;">
                    <span style="color:#ffffff50;font-size:12px;">DESCRIPTION</span><br/>
                    <span style="color:#fff;font-size:14px;font-weight:600;">
                      Support — Kier Studious Portfolio
                    </span>
                  </td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- DIVIDER -->
          <tr>
            <td style="padding:8px 40px 20px;">
              <div style="height:1px;background:linear-gradient(
                to right,transparent,#299FF130,#299FF1,#299FF130,transparent);"></div>
            </td>
          </tr>

          <!-- PRANK MESSAGE -->
          <tr>
            <td style="padding:0 40px 32px;">
              <div style="background:#0d2a3e;border-radius:12px;
                          border-left:4px solid #299FF1;padding:20px 24px;">
                <p style="color:#299FF1;font-size:15px;font-weight:700;
                           margin:0 0 8px;">
                  😂 You've been pranked!
                </p>
                <p style="color:#ffffffcc;font-size:14px;line-height:1.7;margin:0;">
                  No actual payment was made and no money was charged.
                  This was just a fun little prank from <strong style="color:#299FF1;">Kier Studious</strong>!
                  <br/><br/>
                  But seriously — thank you so much for clicking
                  <em>Support Me</em>. It genuinely means a lot. 💙
                </p>
              </div>
            </td>
          </tr>

          <!-- FOOTER -->
          <tr>
            <td style="background:#0a0a0a;padding:20px 40px;text-align:center;
                        border-top:1px solid #299FF120;">
              <p style="color:#ffffff30;font-size:12px;margin:0;">
                © 2026 Kier Studious &nbsp;|&nbsp;
                This is a simulated receipt for entertainment purposes only.
              </p>
            </td>
          </tr>

        </table>
      </td>
    </tr>
  </table>
</body>
</html>
        """

        msg.attach(MIMEText(html, "html"))

        with smtplib.SMTP_SSL("smtp.gmail.com", 465) as server:
            server.login(GMAIL_USER, GMAIL_APP_PASSWORD)
            server.sendmail(GMAIL_USER, request.to, msg.as_string())

        return {"success": True}

    except Exception as e:
        print(f"Email error: {e}")
        return {"success": False, "error": str(e)}


# ── New route: portfolio contact form ──────────────────────────────────────────
@app.post("/api/send-email")
def send_contact_email(form: ContactRequest):
    try:
        msg_html = form.message.replace("\n", "<br>")

        # 1. Notification email to YOU
        notify = MIMEMultipart("alternative")
        notify["Subject"] = f"📬 New Message from {form.name} — Kier Studious"
        notify["From"]    = f"Kier Studious Portfolio <{GMAIL_USER}>"
        notify["To"]      = GMAIL_USER
        notify["Reply-To"] = form.email
        notify.attach(MIMEText(f"""
<!DOCTYPE html>
<html>
<body style="margin:0;padding:0;background:#0a0a0f;font-family:'Segoe UI',Arial,sans-serif;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background:#0a0a0f;padding:40px 0;">
    <tr><td align="center">
      <table width="540" cellpadding="0" cellspacing="0"
             style="background:#0f0f0f;border-radius:16px;border:1px solid #00C6FF;overflow:hidden;">

        <!-- HEADER -->
        <tr>
          <td style="background:linear-gradient(135deg,#001f3d,#0a1628);padding:28px 36px;">
            <div style="border-left:4px solid #00C6FF;padding-left:14px;">
              <h2 style="margin:0;color:#00C6FF;font-size:18px;font-weight:700;">
                New Contact Form Submission
              </h2>
              <p style="margin:4px 0 0;color:#ffffff50;font-size:12px;letter-spacing:1px;">
                KIER STUDIOUS PORTFOLIO
              </p>
            </div>
          </td>
        </tr>

        <!-- DETAILS TABLE -->
        <tr>
          <td style="padding:24px 36px 8px;">
            <table width="100%" cellpadding="0" cellspacing="0">
              <tr>
                <td style="padding:12px 16px;background:#111827;border-radius:8px 8px 0 0;
                            color:#ffffff50;font-size:11px;text-transform:uppercase;
                            letter-spacing:1px;width:110px;vertical-align:top;">From</td>
                <td style="padding:12px 16px;background:#111827;border-radius:8px 8px 0 0;
                            color:#fff;font-size:14px;font-weight:600;">{form.name}</td>
              </tr>
              <tr>
                <td style="padding:12px 16px;background:#0d1117;color:#ffffff50;
                            font-size:11px;text-transform:uppercase;letter-spacing:1px;vertical-align:top;">Email</td>
                <td style="padding:12px 16px;background:#0d1117;font-size:14px;">
                  <a href="mailto:{form.email}" style="color:#00C6FF;text-decoration:none;">
                    {form.email}
                  </a>
                </td>
              </tr>
              <tr>
                <td style="padding:12px 16px;background:#111827;border-radius:0 0 8px 8px;
                            color:#ffffff50;font-size:11px;text-transform:uppercase;
                            letter-spacing:1px;vertical-align:top;">Message</td>
                <td style="padding:12px 16px;background:#111827;border-radius:0 0 8px 8px;
                            color:#e0e0e0;font-size:14px;line-height:1.7;">{msg_html}</td>
              </tr>
            </table>
          </td>
        </tr>

        <!-- REPLY BUTTON -->
        <tr>
          <td style="padding:20px 36px 32px;">
            <a href="mailto:{form.email}?subject=Re: Your message to Kier Studious"
               style="display:inline-block;background:#00C6FF;color:#000;
                      padding:12px 28px;border-radius:8px;text-decoration:none;
                      font-weight:700;font-size:14px;">
              ↩ Reply to {form.name}
            </a>
          </td>
        </tr>

        <!-- FOOTER -->
        <tr>
          <td style="background:#0a0a0a;padding:16px 36px;text-align:center;
                      border-top:1px solid #ffffff10;">
            <p style="color:#ffffff25;font-size:11px;margin:0;">
              Sent automatically from your portfolio contact form.
            </p>
          </td>
        </tr>

      </table>
    </td></tr>
  </table>
</body>
</html>
        """, "html"))

        with smtplib.SMTP_SSL("smtp.gmail.com", 465) as server:
            server.login(GMAIL_USER, GMAIL_APP_PASSWORD)
            server.sendmail(GMAIL_USER, GMAIL_USER, notify.as_string())

        # 2. Auto-reply confirmation to the VISITOR
        reply = MIMEMultipart("alternative")
        reply["Subject"] = f"✅ Got your message, {form.name}!"
        reply["From"]    = f"Kier Studious <{GMAIL_USER}>"
        reply["To"]      = form.email
        reply.attach(MIMEText(f"""
<!DOCTYPE html>
<html>
<body style="margin:0;padding:0;background:#0a0a0f;font-family:'Segoe UI',Arial,sans-serif;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background:#0a0a0f;padding:40px 0;">
    <tr><td align="center">
      <table width="520" cellpadding="0" cellspacing="0"
             style="background:#0f0f0f;border-radius:16px;border:1px solid #00C6FF;overflow:hidden;">

        <!-- HEADER -->
        <tr>
          <td style="background:linear-gradient(135deg,#001f3d,#0a1628);
                      padding:32px 36px;text-align:center;">
            <h1 style="margin:0;color:#00C6FF;font-size:22px;font-weight:700;">
              Hey {form.name}! 👋
            </h1>
            <p style="margin:8px 0 0;color:#ffffff60;font-size:13px;">
              Thanks for reaching out via Kier Studious Portfolio
            </p>
          </td>
        </tr>

        <!-- BODY -->
        <tr>
          <td style="padding:28px 36px;">
            <p style="font-size:15px;line-height:1.8;color:#cccccc;margin:0 0 20px;">
              I've received your message and will get back to you
              <strong style="color:#fff;">within 24 hours</strong>. 🚀
            </p>

            <!-- Message recap -->
            <div style="background:#0d1a2e;border-radius:10px;padding:18px 22px;
                        border-left:3px solid #00C6FF;">
              <p style="margin:0 0 8px;color:#ffffff50;font-size:11px;
                         text-transform:uppercase;letter-spacing:1px;">Your message</p>
              <p style="margin:0;color:#cccccc;font-size:13px;
                         line-height:1.7;font-style:italic;">"{msg_html}"</p>
            </div>
          </td>
        </tr>

        <!-- FOOTER -->
        <tr>
          <td style="background:#0a0a0a;padding:18px 36px;text-align:center;
                      border-top:1px solid #ffffff10;">
            <p style="color:#ffffff30;font-size:12px;margin:0;">
              Kier Studious &nbsp;·&nbsp; Manila, Philippines 🇵🇭
            </p>
          </td>
        </tr>

      </table>
    </td></tr>
  </table>
</body>
</html>
        """, "html"))

        with smtplib.SMTP_SSL("smtp.gmail.com", 465) as server:
            server.login(GMAIL_USER, GMAIL_APP_PASSWORD)
            server.sendmail(GMAIL_USER, form.email, reply.as_string())

        return {"success": True, "message": "Emails sent successfully."}

    except Exception as e:
        print(f"Contact email error: {e}")
        raise HTTPException(status_code=500, detail=str(e))
      