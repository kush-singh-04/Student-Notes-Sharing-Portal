# Student Notes Sharing Portal

A complete, production-ready Dynamic Web Application built with Java Servlets, JSP, JDBC, MySQL, and Bootstrap 5, running on Apache Tomcat 10.1.

---

## 📂 Project Structure

```text
StudentNotesPortal/
├── .settings/                  # Eclipse settings
├── build/                      # Build outputs
├── src/
│   └── main/
│       ├── java/
│       │   ├── db/
│       │   │   └── DBConnection.java     # Database Connection management class
│       │   └── servlet/
│       │       ├── RegisterServlet.java  # Student Registration controller
│       │       ├── LoginServlet.java     # Authentication controller (Students/Admins)
│       │       ├── LogoutServlet.java    # Session termination controller
│       │       ├── UploadServlet.java    # Secure multipart file uploading logic
│       │       ├── DeleteNoteServlet.java# File and database record deletion controller
│       │       ├── DownloadServlet.java  # Secure file streaming controller
│       │       └── DeleteUserServlet.java# Administrative student cleanup controller
│       └── webapp/
│           ├── css/
│           │   └── style.css             # Custom premium stylesheet (HSL colors, animations)
│           ├── js/
│           │   └── validation.js         # Client-side form & file upload validator
│           ├── uploads/                  # Storage folder for uploaded documents
│           ├── WEB-INF/
│           │   ├── lib/                  # Location for MySQL Connector/J Jar
│           │   └── web.xml               # Deployment descriptor (Welcome files, error codes)
│           ├── index.jsp                 # Landing page with stats
│           ├── register.jsp              # Student registration interface
│           ├── login.jsp                 # Student login interface
│           ├── dashboard.jsp             # Student workspace and statistics
│           ├── upload.jsp                # Note upload submission form
│           ├── notes.jsp                 # Course material search/filter repository
│           ├── profile.jsp               # Student profile page
│           ├── adminLogin.jsp            # Admin portal gateway
│           └── adminDashboard.jsp        # Admin panel (user and notes management)
├── schema.sql                    # Database setup script
└── README.md                     # Setup guide, Error fixes, and Viva QA
```

---

## 🛠️ Step-by-Step Execution Guide

### 1. MySQL Database Configuration
1. Open your MySQL Command Line Client or MySQL Workbench.
2. Log in using your root username and password (`Kush@12345`).
3. Run the SQL script found in `schema.sql` to initialize the database:
   ```sql
   SOURCE c:/Users/kushk/eclipse-workspace/StudentNotesPortal/schema.sql;
   ```
4. This creates the database `notes_portal`, tables (`users`, `admins`, `notes`), and inserts the default admin credentials (`admin` / `admin123`).

### 2. Eclipse IDE Setup
1. Launch **Eclipse IDE for Enterprise Java and Web Developers** (Enterprise Edition).
2. Go to **File -> Import... -> General -> Existing Projects into Workspace** and select the root folder `StudentNotesPortal` to load the project.

### 3. Apache Tomcat 10.1 Configuration
1. In Eclipse, open the **Servers** view (window -> Show View -> Servers).
2. Click **No servers are available. Click this link to create a new server...** (or right-click -> New -> Server).
3. Select **Apache -> Tomcat v10.1 Server**. Click **Next**.
4. Browse to your Tomcat 10.1 installation directory. Select JRE version and click **Next**.
5. Move `StudentNotesPortal` from the "Available" column to the "Configured" column. Click **Finish**.

### 4. MySQL Connector/J Setup (CRITICAL STEP)
To connect servlets to MySQL:
1. Locate your MySQL JDBC Connector file: `mysql-connector-j-9.6.0.jar`.
2. **Copy this JAR file** and paste it into the `src/main/webapp/WEB-INF/lib/` folder.
   > [!IMPORTANT]
   > Copying the JAR into `WEB-INF/lib` is mandatory. Eclipse builds are configured to look there, and Tomcat loads runtime classes directly from the deployment's `WEB-INF/lib` folder. Failing to do this causes a `ClassNotFoundException` at runtime.

### 5. Running the Application
1. Right-click the project `StudentNotesPortal` in Eclipse's Project Explorer.
2. Select **Run As -> Run on Server**.
3. Choose the Tomcat 10.1 server, click **Finish**.
4. The application will start and the built-in browser (or your external browser) will load the landing page at `http://localhost:8080/StudentNotesPortal/`.

---

## 🌐 Git Upload & Render Cloud Deployment

### GitHub Repository Setup
1. Open Git Bash or a terminal inside your project directory.
2. Initialize repository and commit code:
   ```bash
   git init
   git add .
   git commit -m "Initial commit of Student Notes Sharing Portal"
   ```
3. Create a public repository on GitHub, then link and push:
   ```bash
   git remote add origin https://github.com/yourusername/StudentNotesPortal.git
   git branch -M main
   git push -u origin main
   ```

### Cloud Deployment (via Render / Docker)
Since Render does not run Tomcat natively out-of-the-box, the standard approach is using a Dockerfile:
1. Create a `Dockerfile` at the project root:
   ```dockerfile
   FROM tomcat:10.1-jdk21-openjdk-slim
   RUN rm -rf /usr/local/tomcat/webapps/*
   COPY src/main/webapp/ /usr/local/tomcat/webapps/ROOT/
   # Pre-compile source files or compile locally to export war, then copy war into webapps
   ```
2. Link your GitHub repository to Render as a **Web Service**.
3. Render automatically reads the Dockerfile, builds the container with Tomcat 10.1, and deploys the app publicly!
4. Configure a managed MySQL database on a service like Aiven or AWS RDS and update variables in `DBConnection.java` to point to the remote MySQL host.

---

## ❌ Common Error Fixes

### 1. `java.lang.ClassNotFoundException: com.mysql.cj.jdbc.Driver`
* **Cause**: Tomcat cannot locate the MySQL Connector JAR at runtime.
* **Fix**: Ensure the `mysql-connector-j-x.x.x.jar` is placed inside the `src/main/webapp/WEB-INF/lib/` directory and restart the Tomcat server in Eclipse.

### 2. HTTP Status 404 - Not Found
* **Cause**: Tomcat started, but cannot map the URL pattern to your servlet, or files are in incorrect folders.
* **Fix**: Ensure welcome pages are at `src/main/webapp/index.jsp` and Servlets have proper `@WebServlet("/ServletName")` annotations corresponding to form `action="..."` parameters.

### 3. Tomcat Port 8080 Conflict Error
* **Cause**: Another service (like Oracle, Jenkins, or an active Node process) is using port 8080.
* **Fix**: Open the **Servers** view in Eclipse, double-click the Tomcat Server, and in the configuration panel, change the HTTP port from `8080` to `8081` or `8082`. Save and restart.

### 4. File Upload Failure / File Size Limit Exceeded
* **Cause**: The notes file exceeds the limit defined in `UploadServlet.java`.
* **Fix**: Adjust `maxFileSize` and `maxRequestSize` annotations in `UploadServlet.java` to larger values (e.g. increase from `10MB` to `20MB`).

---

## 🎓 Viva Questions and Answers

**Q1: Why did you use Tomcat 10.1 instead of older Tomcat 9?**
> **A**: Tomcat 10+ implements the modern **Jakarta EE** namespace, replacing the old `javax.servlet` packages with `jakarta.servlet`. Using Tomcat 10.1 ensures compilation and compatibility with modern Enterprise Java standards.

**Q2: What is a PreparedStatement and why is it preferred over Statement?**
> **A**: `PreparedStatement` pre-compiles the SQL query. It is preferred because:
> 1. It prevents **SQL Injection** attacks by using parameter placeholders (`?`) to automatically sanitize inputs.
> 2. It performs faster for repeated executions because the database parses the query execution plan only once.

**Q3: How is Session Management handled in this project?**
> **A**: Session management is handled using the `HttpSession` API. When a student logs in successfully:
> - `request.getSession(true)` creates or retrieves a session.
> - Student identifiers are bound using `session.setAttribute("userId", id)`.
> - Pages like `dashboard.jsp` check for session existence. If `session.getAttribute("userId") == null`, they redirect the user back to the login page.
> - Calling `session.invalidate()` inside `LogoutServlet` clears all stored session attributes.

**Q4: How did you implement secure file upload restrictions?**
> **A**: File upload security is handled in three layers:
> 1. **Client-side**: JavaScript in `validation.js` checks the file size (<10MB) and extensions before submission.
> 2. **Server-side extension validation**: `UploadServlet.java` extracts the file extension and compares it against an allowed whitelist (`pdf`, `doc`, `docx`, `ppt`, `pptx`).
> 3. **Filename sanitization & uniqueness**: Special characters are replaced to prevent directory traversal attacks, and `System.currentTimeMillis()` is prepended to filenames to prevent uploads from overwriting existing files.

**Q5: What is the role of `web.xml`?**
> **A**: `web.xml` is the deployment descriptor. It defines global web configurations, sets up default welcome files (`index.jsp`), defines global session timeout configurations, and registers HTTP error code handler redirection pages (like 404 and 500 error handlers).
