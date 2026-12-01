import json
import urllib.request

# SETTINGS

SEC_URL = "https://www.sec.gov/files/company_tickers.json"
OUTPUT_FILE = "companies.json"
MAX_COMPANIES = 20000

# SEC requests should identify the application/user.
USER_AGENT = "TickerExtractor/1.0 your_email@example.com"

# DOWNLOAD SEC DATA
print("Downloading company data from SEC...")

request = urllib.request.Request(SEC_URL, headers={"User-Agent": USER_AGENT})
with urllib.request.urlopen(request) as response:
    data = json.load(response)

# CONVERT TO SIMPLE FORMAT

companies = []

for entry in data.values():

    ticker = entry.get("ticker")
    name = entry.get("title")

    if not ticker or not name:
        continue

    companies.append({
        "ticker": ticker,
        "name": name
    })

    if len(companies) >= MAX_COMPANIES:
        break


# ============================================================
# SAVE LOCAL JSON
# ============================================================

with open(OUTPUT_FILE, "w", encoding="utf-8") as file:
    json.dump(companies, file, indent=4)


print(f"Saved {len(companies)} companies to {OUTPUT_FILE}")