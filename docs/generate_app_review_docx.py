from docx import Document
from docx.shared import Pt, Inches, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn

path = r"e:\Khayati\khayati-mobile\docs\Khayati_App_Store_Review_Response.docx"
doc = Document()

for section in doc.sections:
    section.top_margin = Inches(0.8)
    section.bottom_margin = Inches(0.8)
    section.left_margin = Inches(0.9)
    section.right_margin = Inches(0.9)


def set_run_font(run, size=11, bold=False, color=None):
    run.font.name = "Calibri"
    run._element.rPr.rFonts.set(qn("w:eastAsia"), "Calibri")
    run.font.size = Pt(size)
    run.bold = bold
    if color:
        run.font.color.rgb = color


def add_heading_custom(text, level=1):
    p = doc.add_heading(text, level=level)
    for run in p.runs:
        set_run_font(
            run,
            size=16 if level == 1 else 13,
            bold=True,
            color=RGBColor(0x00, 0x59, 0x4E),
        )
    return p


def add_para(text, bold=False, size=11):
    p = doc.add_paragraph()
    run = p.add_run(text)
    set_run_font(run, size=size, bold=bold)
    p.paragraph_format.space_after = Pt(6)
    return p


def add_bullet(text):
    p = doc.add_paragraph(style="List Bullet")
    run = p.add_run(text)
    set_run_font(run, size=11)
    return p


title = doc.add_paragraph()
title.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = title.add_run("KHAYATI — App Store Review Response")
set_run_font(r, size=20, bold=True, color=RGBColor(0x00, 0x59, 0x4E))

sub = doc.add_paragraph()
sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = sub.add_run("Guideline 2.1 — Information Needed (New App Submission)")
set_run_font(r, size=12, bold=True)

meta = doc.add_paragraph()
meta.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = meta.add_run(
    "App Name: Khayati\n"
    "Bundle ID: com.os.khayati.app\n"
    "Platform: iOS\n"
    "Website: https://khayati.ae\n"
    "Support: support@khayaty.com / +971 50 123 4567"
)
set_run_font(r, size=10)

doc.add_paragraph()

add_heading_custom("Introduction for App Review", 1)
add_para(
    "Thank you for reviewing Khayati. This document answers all six information requests, "
    "includes demo login credentials for every account type, describes how to test main features, "
    "lists external services, and addresses common Guideline 2.1 / 2.3.3 / 3.1.1 checks. "
    "A screen recording on a physical iPhone is ready and linked below."
)

add_heading_custom("Screen Recording", 2)
add_para(
    "PLACEHOLDER — paste your video link here before sending to Apple:",
    bold=True,
)
add_para("Screen recording URL: _______________________________________________")
add_para(
    "The recording was captured on a physical iPhone running a recent iOS version. "
    "It starts from launching the app and demonstrates login, the main customer flow, "
    "provider access (as applicable), and the account deletion path."
)

add_heading_custom("1. Screen Recording — What Is Demonstrated", 1)
add_bullet("App launch from the home screen (splash → login)")
add_bullet("Account login with demo credentials (OTP flow)")
add_bullet("Typical customer user flow (home, browsing / ordering, profile)")
add_bullet("Account deletion flow (Profile → Delete Account)")
add_bullet("Optional: provider/tailor login and dashboard")
add_para(
    "Account registration is available in-app (Customer and Provider roles). "
    "Account deletion is implemented in-app and also documented at: "
    "https://khayati.ae/delete-account"
)

add_heading_custom("2. App Purpose and Target Audience", 1)
add_para("Purpose", bold=True)
add_para(
    "Khayati is a smart marketplace specializing in tailoring and fashion services in the UAE. "
    "It connects customers with professional tailors and clothing providers so users can browse "
    "ready-made products, request custom garments, chat with providers, track orders in real time, "
    "and use loyalty rewards — with transparent pricing and quality-focused workflows."
)
add_para("Problem it solves", bold=True)
add_para(
    "Finding trusted local tailors, requesting custom work with clear requirements "
    "(measurements, budget, designs), comparing offers, communicating securely, and completing "
    "payment for physical/tailoring services is fragmented. Khayati brings this into one mobile app."
)
add_para("Target audience", bold=True)
add_bullet("Customers in the UAE seeking ready-made clothing and custom tailoring")
add_bullet("Independent tailors")
add_bullet("Shop owners / store tailors")
add_bullet("Comprehensive tailor businesses")
add_para("Value provided", bold=True)
add_bullet(
    "One place to discover providers, place orders, chat, pay, and track progress"
)
add_bullet("Role-based experience for customers and multiple provider types")
add_bullet("Loyalty points and promotions for customers")
add_bullet("Arabic / English / Urdu localization for UAE users")

add_heading_custom("3. Setup Instructions and Demo Login Credentials", 1)
add_para(
    "No special configuration or sample files are required. Install the build under review, "
    "open the app, and sign in with the credentials below. Country code: +971 (United Arab Emirates)."
)

add_heading_custom("Demo accounts (OTP for all: 000000)", 2)
add_para("Password (where applicable): Demo@123", bold=True)
add_para("Coupon code (optional testing): KHAYATI10")

table = doc.add_table(rows=5, cols=4)
table.style = "Table Grid"
headers = ["Role", "Full name", "Phone (enter in app)", "OTP"]
rows = [
    ["Customer (user)", "Sara Khayati", "0000971  (E.164: 9710000971)", "000000"],
    [
        "Independent tailor",
        "Ahmed Independent",
        "0000972  (E.164: 9710000972)",
        "000000",
    ],
    ["Shop owner", "Ahmed Shop", "0000973  (E.164: 9710000973)", "000000"],
    [
        "Comprehensive tailor",
        "Fatima Comprehensive",
        "0000974  (E.164: 9710000974)",
        "000000",
    ],
]
for i, h in enumerate(headers):
    cell = table.rows[0].cells[i]
    cell.text = h
    for p in cell.paragraphs:
        for run in p.runs:
            set_run_font(run, size=10, bold=True)
for r_i, row in enumerate(rows, start=1):
    for c_i, val in enumerate(row):
        cell = table.rows[r_i].cells[c_i]
        cell.text = val
        for p in cell.paragraphs:
            for run in p.runs:
                set_run_font(run, size=10)

doc.add_paragraph()
add_para("How to log in (customer — recommended for primary review)", bold=True)
add_bullet("Open Khayati")
add_bullet("On Log In, keep country code +971")
add_bullet("Enter phone: 0000971")
add_bullet("Tap Log In")
add_bullet("Enter OTP: 000000")
add_bullet("You will land in the customer experience (home / orders / profile)")

add_para("How to test main features", bold=True)
add_bullet(
    "Customer: Home, shops/products, custom order request, cart/checkout, orders, chat, loyalty, profile"
)
add_bullet(
    "Provider roles: Log in with 0000972 / 0000973 / 0000974 + OTP 000000 to see provider dashboards"
)
add_bullet(
    "Account deletion: Profile → Delete Account → confirm "
    "(also https://khayati.ae/delete-account)"
)
add_bullet("Support: Profile / App Information → Contact Us (support@khayaty.com)")

add_para("Suggested App Review Information sign-in fields", bold=True)
add_para("Sign-in required: Yes")
add_para("Username / Phone: +971 0000971  (or 0000971 with +971 selected)")
add_para("Password / OTP: 000000")
add_para(
    "Notes: Please also try provider phones 0000972, 0000973, 0000974 with OTP 000000."
)

add_heading_custom("4. External Services, Tools, and Platforms", 1)
add_bullet(
    "Khayati Backend API — https://api.khayati.ae/api/v1/ "
    "(authentication, catalog, orders, loyalty, profiles)"
)
add_bullet("Realtime chat — Socket.IO on https://api.khayati.ae")
add_bullet("Firebase Cloud Messaging (FCM) — push notifications")
add_bullet(
    "Google Maps SDK — maps and location picker for addresses / tailor locations"
)
add_bullet(
    "Telr — payment gateway for checkout of physical/tailoring orders "
    "(web checkout URL opened in-app; not Apple IAP for digital content)"
)
add_bullet(
    "Website / legal — https://khayati.ae (privacy, delete-account pages)"
)
add_para(
    "Authentication is phone OTP against the Khayati backend. "
    "There is no generative AI service required for core functionality."
)

add_heading_custom("5. Regional Differences", 1)
add_para(
    "Khayati is designed primarily for the United Arab Emirates (currency AED / د.إ, "
    "phone country code +971). Core features function consistently wherever the app is available. "
    "Content and service providers are UAE-focused. The app supports localization "
    "(Arabic, English, Urdu) but does not ship materially different feature sets by region "
    "beyond language and UAE market focus."
)

add_heading_custom("6. Regulated Industry / Protected Material", 1)
add_para(
    "Khayati is a consumer marketplace for tailoring and clothing services. It is not a banking, "
    "healthcare, gambling, or similarly highly regulated product. We do not redistribute protected "
    "third-party media libraries requiring special licenses beyond standard terms for Google Maps "
    "and Firebase. Payments for real-world goods/services are processed via Telr according to "
    "applicable UAE commercial practices. No additional industry credentials are required for "
    "this submission."
)

add_heading_custom("Responses to Apple’s Pre-Resubmission Checks", 1)

add_para("Account deletion", bold=True)
add_para(
    "Users who can register can delete their account in-app: Profile → Delete Account "
    "(typed confirmation). Web fallback: https://khayati.ae/delete-account"
)

add_para("User-generated content", bold=True)
add_para(
    "Users may upload profile/order images and chat with providers. Inappropriate content or "
    "users can be escalated via Contact Us / support (support@khayaty.com). Backend moderators "
    "review reports. If Apple requires dedicated in-app report/block controls beyond support "
    "contact, we will add them in a follow-up build."
)

add_para("Paid features / Payments / IAP (Guideline 3.1.1)", bold=True)
add_para(
    "Khayati does not sell digital unlockable content via Apple In-App Purchase. Payments are "
    "for physical goods and real-world tailoring services, completed through Telr hosted checkout "
    "(payment URL). Reviewers can browse flows with demo accounts; completing a live card charge "
    "is not required to evaluate core non-payment features. No IAP products are configured because "
    "they are not applicable to this business model."
)

add_para("App stability", bold=True)
add_para(
    "Builds are tested on physical iPhones via TestFlight before submission. Please use the demo "
    "accounts above on the submitted binary."
)

add_para("Screenshots (Guideline 2.3.3)", bold=True)
add_para(
    "App Store screenshots show the actual app in use (home, browsing, orders/features), "
    "not only splash or login art."
)

add_para("Business / limited distribution (Guideline 3.2)", bold=True)
add_para(
    "Khayati is a public consumer and provider marketplace for the UAE, not an internal "
    "employee-only enterprise app. App Store public distribution is the intended channel."
)

add_heading_custom(
    "Short Version — Paste into App Review Information → Notes", 1
)
notes = doc.add_paragraph()
run = notes.add_run(
    "Khayati connects UAE customers with tailors/providers for ready-made and custom clothing. "
    "DEMO LOGINS (+971): Customer 0000971, Independent tailor 0000972, Shop owner 0000973, "
    "Comprehensive tailor 0000974. OTP for all: 000000. Password if prompted: Demo@123. "
    "Delete account: Profile → Delete Account (also https://khayati.ae/delete-account). "
    "Services: api.khayati.ae, Firebase FCM, Google Maps, Socket.IO chat, Telr payments for "
    "physical/tailoring services (no Apple IAP). Region: UAE-focused (AED), features consistent "
    "across availability. Screen recording: [PASTE LINK]. Support: support@khayaty.com."
)
set_run_font(run, size=10)

add_heading_custom("What You Should Do Now (Checklist)", 1)
add_bullet(
    "1. Upload the screen recording to Drive/Dropbox/unlisted YouTube and paste the link in this doc + ASC Reply"
)
add_bullet(
    "2. Copy Section 1–6 answers into App Store Connect → Resolution Center → Reply to App Review"
)
add_bullet(
    "3. Paste the Short Version into App Review Information → Notes (for future submissions)"
)
add_bullet("4. Fill Sign-in required = Yes, phone 0000971 / OTP 000000")
add_bullet("5. Confirm screenshots show real app screens")
add_bullet(
    "6. Submit / continue review — do not only send a vague message without credentials + video"
)

add_heading_custom("Contact for App Review", 1)
add_para(
    "Developer / App contact email: support@khayaty.com "
    "(or your Account Holder email in ASC)"
)
add_para("Phone: +971 50 123 4567")
add_para("Website: https://khayati.ae")

footer = doc.add_paragraph()
footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = footer.add_run(
    "\n— End of App Store Review Response Document —\n"
    "Khayati / com.os.khayati.app"
)
set_run_font(r, size=9, color=RGBColor(0x66, 0x66, 0x66))

doc.save(path)
print(path)
