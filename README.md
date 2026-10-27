# ClauseGuard - Contract Risk Review and Management System (Phase 1)

ClauseGuard lets you save contracts, scan their text for six clause categories, review the findings, and print a report.

> **Important:** This is an educational prototype. It gives *preliminary, rule-based* findings. It is **not legal advice** and cannot prove a contract is legally compliant. Use demo or sample text, never real confidential contracts, while learning.

**Phase 1 has no login.** It listens only on your own computer (`127.0.0.1`). Do not put it on the internet.

Other guides in the `docs` folder:

| File | What it is |
|---|---|
| `docs/TROUBLESHOOTING.md` | Fixes for 13 common beginner errors |
| `docs/TESTING.md` | Testing checklist with expected results |
| `docs/LEARN.md` | Simple explanations: HTML, Node, Express, MySQL, APIs and more |

---

## 1. What is implemented in Phase 1

- Dashboard with 4 statistic cards, 2 Chart.js charts and a recent-contracts table (all numbers come from MySQL)
- Contracts: create, list, search, filter by type and status, sort, paginate, open, edit details, archive/restore, delete (with confirmation)
- Load a `.txt` file into the contract text box (read in memory, never stored)
- Rule-based scanner for Confidentiality, Termination, Data Protection, Governing Law, Liability, Renewal
- Findings page: search, filter by category/severity/workflow/detection, change severity, change workflow status, assign reviewer, comment, resolve, reopen, accept risk
- Review status workflow with rules (Draft, In Review, Ready for Internal Review, Archived)
- Reports page with a print-friendly layout (use the browser's *Save as PDF*)
- Settings page: about, scanner rules (read-only), policies, planned features
- Server-side validation, parameterized SQL, central error handling, request size limits

## 2. Known limitations (please read)

- **No login, no users, no permissions.** Anyone who can open the address sees everything.
- Keyword matching is simple. It can miss clauses written in other words, and it can match text that is not really a clause. "Present" does not mean "good".
- English-style text only. Scanning other languages is not designed or tested.
- Contract text cannot be edited after saving (so scan results stay consistent). Create a new contract instead.
- Only plain `.txt` upload. PDF and DOCX arrive in Phase 2.
- No audit history yet (only "last updated" and "last scanned" dates). Planned for Phase 2.
- Charts and icons load from a CDN and need internet. Without internet the page still works: charts become simple number lists and every icon has a text label.
- Dates are shown in your browser's time zone; times saved by MySQL use the server's time zone.
- No PDF library: "Print Report" uses your browser's print dialog.
- **The code has been syntax-checked and the scanner/validation unit tests pass (`npm test`), but it was written in an environment with no MySQL and no internet, so the server and database were not run end-to-end before delivery.** Please run the checklist in `docs/TESTING.md` and report any problem.

## 3. Folder structure (and why it is simpler than the master prompt)

```
ClauseGuard/
|-- server.js              Starts the server (npm start)
|-- package.json           Project info + list of packages
|-- .env.example           Template for your secret settings
|-- .gitignore             Keeps .env and node_modules out of Git
|-- database/
|   |-- schema.sql         Creates the tables
|   `-- seed.sql           Optional DEMO contracts
|-- scripts/
|   `-- run-sql.js         Runs schema.sql / seed.sql for you (npm run db:init)
|-- src/
|   |-- app.js             Builds the Express app and connects the routes
|   |-- db.js              MySQL connection
|   |-- constants.js       Allowed values (types, statuses, ...)
|   |-- scanner.js         The clause rules and the scanning logic
|   |-- validate.js        Input checks
|   |-- errors.js          One place that turns errors into JSON
|   `-- routes/
|       |-- contracts.js   /api/contracts...
|       |-- findings.js    /api/findings...
|       |-- dashboard.js   /api/dashboard, /api/reports, /api/rules
|       `-- uploads.js     /api/uploads/text
|-- public/                Everything the browser downloads
|   |-- index.html         The one page (all screens live inside it)
|   |-- css/styles.css
|   `-- js/  api.js  dashboard.js  contracts.js  findings.js  reports.js  app.js
|-- tests/scanner.test.js  Automated tests (npm test)
`-- docs/                  TROUBLESHOOTING, TESTING, LEARN
```

Simplifications I chose on purpose, to keep it beginner-friendly:

- **One HTML page** with six screens switched by the address after `#` (for example `#/findings`). This avoids many files, repeated sidebars and broken links between pages. The sidebar still has all six items.
- **No separate `controllers` and `services` folders.** Each route file contains its handlers, and `scanner.js` is the only "service". With about 20 routes, extra layers would hide the flow. In Phase 2, when it grows, we can split them out (see `docs/LEARN.md`).
- **One CSS file** instead of two, and **no `pages/` folder**.
- No empty placeholder files.

## 4. Setup on Windows (step by step)

Blocks marked **PowerShell** run in a terminal. Blocks marked **MySQL** run inside the MySQL command line. Do not mix them up.

### Step 1 - Install Node.js (LTS)

1. Go to https://nodejs.org and download the **LTS** installer. Run it with the default options.
2. Close and reopen PowerShell (or VS Code), then check:

**PowerShell**
```powershell
node -v
npm -v
```
Success looks like version numbers, for example `v22.x.x` and `10.x.x`. ClauseGuard needs Node **18 or newer**.

### Step 2 - Install MySQL

1. Download **MySQL Installer for Windows** from https://dev.mysql.com/downloads/installer/ and install **MySQL Server** (MySQL Workbench is optional but friendly).
2. When asked, set a **root password**. Write it down. Keep the default option that starts MySQL automatically.
3. Check it works: open the Start menu, search **MySQL 8.0 Command Line Client**, type your root password.

Success looks like a `mysql>` prompt. Type `exit` to leave it.

*(Optional but recommended)* create a separate MySQL user for ClauseGuard instead of using root. At the `mysql>` prompt run (choose your own password, do not copy the example):

**MySQL**
```sql
CREATE USER 'clauseguard_user'@'localhost' IDENTIFIED BY 'choose-your-own-password';
GRANT ALL PRIVILEGES ON clauseguard.* TO 'clauseguard_user'@'localhost';
FLUSH PRIVILEGES;
```

### Step 3 - Open the correct project folder in VS Code

1. Unzip `ClauseGuard.zip` to a simple place such as `C:\Projects`. You should get `C:\Projects\ClauseGuard`.
2. In VS Code: **File > Open Folder...** and choose the `ClauseGuard` folder.
3. **How to recognize the right folder:** the Explorer panel on the left must show `package.json`, `server.js`, `src` and `public` *directly*, not inside another `ClauseGuard` folder. If you see only one more folder called `ClauseGuard`, open that inner one instead.
4. Open a terminal: **Terminal > New Terminal**, then check:

**PowerShell**
```powershell
Get-ChildItem package.json
```
Success: it prints one line for `package.json`. If it says it cannot find the path, you are in the wrong folder (see `docs/TROUBLESHOOTING.md`, item 2).

### Step 4 - Install the packages

**PowerShell**
```powershell
npm install
```
Success: it ends with something like `added 80 packages` and a `node_modules` folder appears. (Warnings are normal; red `npm ERR!` lines are not.)

### Step 5 - Create your `.env` file

**PowerShell**
```powershell
Copy-Item .env.example .env
```
Open `.env` in VS Code and replace the placeholders:

```
DB_USER=root                      (or clauseguard_user if you created it)
DB_PASSWORD=your real MySQL password
```
Leave the other lines as they are. Save the file. Never share `.env`; Git ignores it.

### Step 6 - Create the database and tables

**PowerShell**
```powershell
npm run db:init
```
Success: `Done: schema.sql ran successfully on database "clauseguard".`

Verify inside MySQL (Start menu > MySQL 8.0 Command Line Client):

**MySQL**
```sql
USE clauseguard;
SHOW TABLES;
```
Success: two tables, `contracts` and `findings`.

*(Optional)* add two clearly labelled **demo** contracts:

**PowerShell**
```powershell
npm run db:seed
```

### Step 7 - Start the server

**PowerShell**
```powershell
npm start
```
Success: you see both lines
```
ClauseGuard is running at http://localhost:3000
Database: connected.
```
Leave this terminal open. The server runs as long as this window runs.

### Step 8 - Open the app and test the health route

1. Open http://localhost:3000 in your browser. You should see the dashboard.
2. Open http://localhost:3000/api/health. Success: JSON containing `"status":"ok"` and `"database":"connected"`.

Or use a **second** terminal (Terminal > New Terminal, `+` button):

**PowerShell**
```powershell
Invoke-RestMethod http://localhost:3000/api/health
```

### Step 9 - Create a sample contract and scan it

1. Click **New Contract Review** in the sidebar.
2. Fill in: title `Demo Service Agreement`, counterparty `Sample Company`, type `Service Agreement`.
3. Paste this demo text into **Contract text**:

```
1. Services. The Provider will supply consulting services to the Client.
2. Confidentiality. Each party shall keep Confidential Information secret.
3. Term and Renewal. This agreement renews automatically each year.
4. Termination. Either party may terminate with 30 days notice period.
5. Governing Law. This agreement is governed by the laws of the State of Example.
```
4. Keep "Scan for clauses right after saving" ticked and click **Save contract**.

Success: you land on the contract page and see six findings. Confidentiality, Termination, Renewal and Governing Law should say *Present*; Data Protection and Liability should say *Not Detected*.

### Step 10 - Verify the data really is in MySQL

**MySQL**
```sql
USE clauseguard;
SELECT id, title, review_status FROM contracts;
SELECT clause_category, detection_status, severity, workflow_status FROM findings;
```
Success: your contract and six findings appear.

### Step 11 - Stop and start again

- **Stop:** click in the terminal running the server and press **Ctrl + C**.
- **Start again later:** open the `ClauseGuard` folder in VS Code, open a terminal, run:

**PowerShell**
```powershell
npm start
```
(`npm run dev` restarts the server automatically when you change a file.) Your data stays in MySQL, so it is still there.

## 5. API routes

All responses look like `{ "success": true, "data": ... }` or `{ "success": false, "error": { "message", "code", "details" } }`.

| Method | Route | Purpose |
|---|---|---|
| GET | `/api/health` | Server and database check |
| GET | `/api/dashboard/stats` | The four statistic cards |
| GET | `/api/dashboard/charts` | Data for the two charts |
| GET | `/api/contracts` | List. Query: `search, type, status, sort (created/updated/title), order, page, pageSize` |
| GET | `/api/contracts/:id` | One contract with text and findings |
| POST | `/api/contracts` | Create |
| PUT | `/api/contracts/:id` | Edit details and/or change `review_status` (optional `override: true`) |
| DELETE | `/api/contracts/:id` | Delete (findings are deleted too) |
| POST | `/api/contracts/:id/scan` | Scan or re-scan |
| GET | `/api/contracts/:id/findings` | Findings of one contract |
| GET | `/api/findings` | List. Query: `search, category, severity, status, detection, contract_id, sort, page, pageSize` |
| GET | `/api/findings/:id` | One finding |
| PUT | `/api/findings/:id` | Update `severity, workflow_status, assigned_reviewer, reviewer_comment` |
| GET | `/api/reports/summary` | Numbers for the Reports page |
| GET | `/api/rules` | Scanner rules (read-only) |
| POST | `/api/uploads/text` | Read a `.txt` file in memory and return its text |

## 6. Important rules and decisions

**Detection vs workflow status.** *Detection* (Present / Not Detected / Manual Review) is what the keyword scanner saw. *Workflow* (Open / In Progress / Resolved / Accepted Risk) is the human review work. A detected clause may still need review; a missing clause is not automatically a legal defect; a keyword match never resolves anything.

**Detection logic.** Present = a multi-word phrase matched, or two different keywords matched. Manual Review = exactly one single-word keyword matched. Not Detected = nothing matched. Matching ignores case and punctuation and uses whole words, so "renew" does not match "renewable".

**Re-scan policy.** The database allows one finding per contract and clause category. A re-scan updates the detection result, keywords, explanation and suggested action. It keeps your reviewer comment, assigned reviewer, severity and workflow status. Exception: if the detection result changed on a finding that was Resolved or Accepted Risk, it is reopened (Open) so a person looks again. (Because contract text cannot be edited in Phase 1, results only change if you change the rules in `src/scanner.js`.)

**Severity** is a review priority (High / Medium / Low), not a legal risk score. It starts from each rule's default and you can change it.

**Accepted Risk** requires a reviewer comment explaining why.

**Status moves:** Draft -> In Review or Archived. In Review -> Draft, Ready for Internal Review, or Archived. Ready for Internal Review -> In Review or Archived. Archived -> Draft. Draft -> In Review needs a scan first (scanning a Draft moves it to In Review automatically). Ready for Internal Review needs a scan and no Open/In Progress findings, unless you confirm an override.

**Delete policy.** `findings.contract_id` uses `ON DELETE CASCADE`: deleting a contract deletes its findings, so no orphan findings stay behind. The app asks you to confirm first.

**Uploads.** The `.txt` file is held in memory only, checked (extension, size up to 1 MB, not empty, not binary, valid UTF-8), and its text is returned to the form. Nothing is saved to disk. The client's file name is only used to check the `.txt` ending.

## 7. Security notes

Done in Phase 1: parameterized SQL everywhere, sort columns chosen from fixed lists, server-side validation, request size limit, user text escaped before showing, credentials only in `.env`, no contract text in logs or lists, no stack traces sent to the browser, server bound to `127.0.0.1`.

Not done (needed before real use): login, permissions, secure document storage, backups, audit logging, HTTPS, rate limiting and privacy protections. Running on your own laptop is not the same as production security.

## 8. Phase 2 plan (do not start until Phase 1 passes `docs/TESTING.md`)

1. Run the whole checklist, fix any bugs, and commit the working Phase 1 to Git.
2. Add an `audit_log` table and record every contract and finding change (fills the "Review history" box).
3. Add user registration and login (hashed passwords, sessions), then roles such as Admin, Reviewer, Viewer, and protect every route.
4. Add PDF and DOCX text extraction (in memory first), with size and type checks.
5. Add reports by reviewer and by date range, and a CSV export.
6. Improve security: security headers, rate limiting, stricter validation, secure session cookies.
7. Add API tests for the routes (using a separate test database).
8. Split `routes` into `controllers` and `services` once the code grows.
