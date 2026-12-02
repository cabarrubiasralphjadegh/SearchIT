package org.searchit.mobile;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Random;

/**
 * Real multiple-choice questions for the Quiz screen, five for each of the seven
 * categories. In every entry the first answer is the correct one; the quiz shuffles them.
 */
public final class QuizBank {

    /** One question: its category, the text, four answers (the first is correct), a reason. */
    public static final class Q {
        public final String category;
        public final String text;
        public final String[] answers;
        public final String why;

        Q(String category, String text, String why, String... answers) {
            this.category = category;
            this.text = text;
            this.why = why;
            this.answers = answers;
        }
    }

    private static final List<Q> ALL = new ArrayList<>();

    private static void add(String cat, String q, String why, String... a) {
        ALL.add(new Q(cat, q, why, a));
    }

    static {
        String c = "Programming";
        add(c, "Which keyword creates a new object in Java?",
                "new allocates memory for an object and calls its constructor.",
                "new", "class", "this", "static");
        add(c, "Which of these is NOT a primitive data type in Java?",
                "String is a class (an object type). int, boolean and char are primitives.",
                "String", "int", "boolean", "char");
        add(c, "What is the entry point where a Java program starts running?",
                "The JVM looks for public static void main(String[] args).",
                "public static void main(String[] args)", "public void start()",
                "static int run()", "class Main()");
        add(c, "Which OOP concept lets one class reuse the fields and methods of another?",
                "Inheritance: a subclass extends a superclass and gets its members.",
                "Inheritance", "Encapsulation", "Compilation", "Recursion");
        add(c, "In Java, what is the result of 7 / 2 when both numbers are int?",
                "Integer division drops the decimal part, so 7 / 2 is 3.",
                "3", "3.5", "4", "2");

        c = "Computer Fundamentals";
        add(c, "Which part of the computer is called its \"brain\", executing instructions?",
                "The CPU (Central Processing Unit) fetches and executes instructions.",
                "CPU", "Monitor", "Hard drive", "Power supply");
        add(c, "Which memory loses its contents when the power is turned off?",
                "RAM is volatile memory; storage like an SSD keeps data without power.",
                "RAM", "SSD", "Hard disk", "ROM chip storing firmware");
        add(c, "How many bits are there in one byte?",
                "A byte is a group of 8 bits.",
                "8", "4", "16", "10");
        add(c, "Which of these is system software?",
                "An operating system, such as Windows or Linux, manages the hardware and other programs.",
                "An operating system", "A word processor", "A video game", "A web page");
        add(c, "What is the binary number 101 in decimal?",
                "1x4 + 0x2 + 1x1 = 5.",
                "5", "3", "6", "101");

        c = "Networking";
        add(c, "What does the \"IP\" in IP address stand for?",
                "IP means Internet Protocol, the addressing system of the Internet.",
                "Internet Protocol", "Internal Program", "Input Port", "Information Packet");
        add(c, "Which device forwards data between different networks?",
                "A router reads the destination IP address and sends packets toward it.",
                "Router", "Keyboard", "Monitor", "Webcam");
        add(c, "How many layers does the OSI model have?",
                "The OSI model has 7 layers, from Physical up to Application.",
                "7", "4", "5", "9");
        add(c, "Which port does plain HTTP use by default?",
                "HTTP uses port 80. HTTPS uses 443, SSH uses 22.",
                "80", "443", "22", "25");
        add(c, "Which protocol is used to browse websites securely?",
                "HTTPS is HTTP protected by TLS encryption.",
                "HTTPS", "FTP", "SMTP", "DHCP");

        c = "Web Development";
        add(c, "What does HTML stand for?",
                "HyperText Markup Language describes the structure of a web page.",
                "HyperText Markup Language", "High Tech Modern Language",
                "Home Tool Markup Language", "Hyperlink Machine Language");
        add(c, "Which language is used to style a web page (colors, spacing, fonts)?",
                "CSS (Cascading Style Sheets) controls how HTML elements look.",
                "CSS", "SQL", "Java", "XML");
        add(c, "Which HTML tag creates a hyperlink?",
                "The <a> (anchor) tag with an href attribute makes a link.",
                "<a>", "<p>", "<img>", "<div>");
        add(c, "Which language makes web pages interactive inside the browser?",
                "JavaScript runs in the browser and reacts to clicks, typing and more.",
                "JavaScript", "HTML", "CSS", "SQL");
        add(c, "What does the HTTP status code 404 mean?",
                "404 means the server could not find the requested page.",
                "Not Found", "Server Error", "Forbidden", "OK");

        c = "Database Management";
        add(c, "What does SQL stand for?",
                "SQL is the Structured Query Language used to work with relational databases.",
                "Structured Query Language", "Simple Question Logic",
                "System Quality Level", "Sequential Query List");
        add(c, "Which SQL command retrieves data from a table?",
                "SELECT reads rows from one or more tables.",
                "SELECT", "INSERT", "DROP", "UPDATE");
        add(c, "What does a primary key do?",
                "A primary key uniquely identifies each row, so no two rows share it.",
                "Uniquely identifies each row in a table", "Encrypts the table",
                "Deletes duplicate tables", "Sorts the table alphabetically");
        add(c, "Which SQL clause filters rows by a condition?",
                "WHERE keeps only the rows that match the condition.",
                "WHERE", "ORDER BY", "GROUP", "VALUES");
        add(c, "Which SQL command adds a new row to a table?",
                "INSERT INTO adds a new record.",
                "INSERT", "SELECT", "ALTER", "TRUNCATE");

        c = "Cybersecurity";
        add(c, "Which of these is the strongest password?",
                "Long, random passwords mixing letters, numbers and symbols are hardest to guess.",
                "Tr!9#vQ2$mLp7", "password123", "12345678", "myname2004");
        add(c, "What is phishing?",
                "Phishing uses fake emails or sites to trick people into giving away private data.",
                "A fake message or site that tricks you into revealing information",
                "A program that speeds up the Internet", "A way to back up files",
                "A type of firewall");
        add(c, "What does a firewall do?",
                "A firewall monitors network traffic and blocks what its rules do not allow.",
                "Filters incoming and outgoing network traffic", "Repairs corrupted files",
                "Makes the screen brighter", "Stores passwords in plain text");
        add(c, "What does two-factor authentication (2FA) add to a login?",
                "A second proof of identity, such as a code sent to your phone.",
                "A second proof of identity besides the password", "A longer username",
                "A faster Internet connection", "A free antivirus");
        add(c, "Which malware encrypts your files and demands payment to unlock them?",
                "Ransomware locks files and asks for a ransom.",
                "Ransomware", "Spyware", "Adware", "A browser cookie");

        c = "Emerging Technologies";
        add(c, "Which technology stores records in linked blocks that are very hard to alter?",
                "A blockchain chains blocks together using cryptographic hashes.",
                "Blockchain", "Spreadsheet", "Bluetooth", "Defragmentation");
        add(c, "What does the Internet of Things (IoT) mean?",
                "IoT connects everyday physical devices, like sensors and appliances, to the Internet.",
                "Everyday physical devices connected to the Internet",
                "A faster type of Wi-Fi", "A social media website", "A programming language");
        add(c, "What is cloud computing?",
                "Cloud computing delivers servers, storage and software over the Internet on demand.",
                "Using computing services over the Internet instead of only local machines",
                "Predicting the weather with computers", "Storing data only on a USB drive",
                "A type of screen");
        add(c, "What is machine learning?",
                "Machine learning lets a system learn patterns from data instead of being told every rule.",
                "Systems that learn patterns from data", "Repairing broken machines",
                "Typing faster on a keyboard", "Cooling a computer");
        add(c, "What is the main benefit of 5G over 4G?",
                "5G offers higher speed and lower delay (latency).",
                "Higher speed and lower latency", "It needs no towers",
                "It works without any signal", "It makes phones heavier");

        c = "Programming";
        add(c, "Which symbol ends most statements in Java?",
                "Every simple Java statement ends with a semicolon.",
                ";", ":", ".", ",");
        add(c, "Which loop always runs its body at least once?",
                "A do-while loop checks its condition after running the body.",
                "do-while", "while", "for", "for-each");
        add(c, "What does the static keyword mean for a method?",
                "A static method belongs to the class itself, so you can call it without creating an object.",
                "It belongs to the class, not to an object", "It can never be called", "It runs only once at startup", "It hides the method from other classes");
        add(c, "Which keyword makes a class inherit from another class in Java?",
                "A subclass is declared with extends.",
                "extends", "implements", "inherits", "import");
        add(c, "What is the index of the first element of a Java array?",
                "Java arrays are zero-based, so the first element is at index 0.",
                "0", "1", "-1", "It depends on the array");
        add(c, "Which data type stores only true or false?",
                "boolean has exactly two values: true and false.",
                "boolean", "int", "char", "String");
        add(c, "What does the return statement do in a method?",
                "return ends the method and sends a value back to the code that called it.",
                "Ends the method and sends a value back", "Starts a new thread", "Prints text on the screen", "Deletes the method");
        add(c, "Which operator compares two int values for equality in Java?",
                "== compares values; a single = assigns a value.",
                "==", "=", "!=", "=>");
        add(c, "What is a constructor?",
                "A constructor has the same name as its class and runs when an object is created.",
                "A special method that runs when an object is created", "A loop that builds arrays", "A tool that compiles code", "A type of variable");
        add(c, "Which of these correctly declares an int variable named age?",
                "The type comes first, then the name, then an optional value.",
                "int age = 20;", "age int = 20;", "integer age = 20;", "int = age 20;");
        add(c, "What does System.out.println(\"Hi\") do?",
                "It prints the text to the console and then moves to a new line.",
                "Prints Hi and moves to a new line", "Reads text from the keyboard", "Saves Hi to a file", "Compiles the program");
        add(c, "Which keyword starts a block of code that may throw an exception?",
                "try is followed by catch blocks that handle the errors.",
                "try", "final", "super", "void");
        add(c, "What is the file extension of compiled Java bytecode?",
                "javac turns a .java file into a .class file for the JVM.",
                ".class", ".java", ".exe", ".txt");
        add(c, "Which command compiles a Java source file?",
                "javac is the Java compiler.",
                "javac", "java", "jar", "jshell");
        add(c, "What does the private access modifier do?",
                "A private member can be used only inside its own class.",
                "Allows access only inside the same class", "Allows access from anywhere", "Allows access only in the same folder", "Deletes the member after use");
        c = "Computer Fundamentals";
        add(c, "What does CPU stand for?",
                "CPU means Central Processing Unit.",
                "Central Processing Unit", "Computer Power Unit", "Central Program Utility", "Core Processing Update");
        add(c, "Which of these is an input device?",
                "A keyboard sends data into the computer.",
                "Keyboard", "Printer", "Monitor", "Speaker");
        add(c, "Which of these is an output device?",
                "A printer takes data from the computer and produces it on paper.",
                "Printer", "Mouse", "Scanner", "Microphone");
        add(c, "What does RAM stand for?",
                "RAM means Random Access Memory.",
                "Random Access Memory", "Read Active Memory", "Rapid Application Module", "Run Allocation Memory");
        add(c, "Which unit is the largest?",
                "1 GB is larger than 1 MB, 1 KB and 1 byte.",
                "Gigabyte (GB)", "Megabyte (MB)", "Kilobyte (KB)", "Byte");
        add(c, "What is the main job of an operating system?",
                "The OS manages the hardware and lets programs run.",
                "Manage hardware and run programs", "Browse the Internet", "Edit photos", "Protect against all viruses");
        add(c, "Which of these is an operating system?",
                "Linux is an operating system; the others are applications.",
                "Linux", "Chrome", "Excel", "Photoshop");
        add(c, "What does GUI stand for?",
                "GUI means Graphical User Interface: windows, icons and buttons.",
                "Graphical User Interface", "General Utility Interface", "Graphic Unit Input", "Global User Instruction");
        add(c, "Which number system uses only the digits 0 and 1?",
                "Computers store data in binary, base 2.",
                "Binary", "Decimal", "Hexadecimal", "Octal");
        add(c, "Which storage device has no moving parts?",
                "An SSD stores data in flash memory chips.",
                "SSD", "Hard disk drive", "Floppy disk", "CD-ROM");
        add(c, "What is firmware?",
                "Firmware is software stored on a hardware device to control it.",
                "Software stored on a hardware device that controls it", "A type of wall", "A program that edits videos", "A fast Internet plan");
        add(c, "Which component holds the CPU and connects the parts of a computer?",
                "The motherboard is the main circuit board.",
                "Motherboard", "Power cable", "Heat sink", "Webcam");
        add(c, "What is the decimal value of the hexadecimal digit F?",
                "Hexadecimal digits go 0-9 then A=10 up to F=15.",
                "15", "6", "10", "16");
        add(c, "Which of these is an image file extension?",
                ".jpg is a common compressed image format.",
                ".jpg", ".mp3", ".docx", ".zip");
        add(c, "How does an operating system organize your documents on a disk?",
                "Files are organized in folders (directories).",
                "Into files and folders", "Registers", "Pixels", "Packets");
        c = "Networking";
        add(c, "What does LAN stand for?",
                "A LAN is a network in a small area, like a home or a school.",
                "Local Area Network", "Large Access Node", "Linked Area Number", "Long Antenna Network");
        add(c, "What does DNS do?",
                "DNS turns a name like example.com into an IP address.",
                "Translates domain names into IP addresses", "Encrypts your emails", "Cools the router", "Blocks all advertisements");
        add(c, "What does DHCP do?",
                "DHCP gives devices an IP address automatically when they join a network.",
                "Automatically assigns IP addresses to devices", "Stores web pages", "Scans for viruses", "Sends email");
        add(c, "How many bits long is an IPv4 address?",
                "IPv4 addresses have 32 bits, written as four numbers from 0 to 255.",
                "32", "16", "64", "128");
        add(c, "Which is the lowest layer of the OSI model?",
                "Layer 1, the Physical layer, deals with cables and signals.",
                "Physical", "Application", "Transport", "Network");
        add(c, "Which protocol is used to send email?",
                "SMTP (Simple Mail Transfer Protocol) sends mail between servers.",
                "SMTP", "HTTP", "FTP", "SSH");
        add(c, "Which device connects computers in the same LAN and forwards data by MAC address?",
                "A switch learns MAC addresses and sends frames to the right port.",
                "Switch", "Modem antenna", "Speaker", "Projector");
        add(c, "What does the ping command test?",
                "ping shows whether another host replies and how long it takes.",
                "Whether a host is reachable and how fast it replies", "How much storage a disk has", "The color of a monitor", "The speed of the CPU");
        add(c, "Which transport protocol is connection-oriented and reliable?",
                "TCP sets up a connection and makes sure data arrives in order.",
                "TCP", "UDP", "ARP", "ICMP");
        add(c, "What is a MAC address?",
                "A MAC address is the hardware address of a network interface card.",
                "The hardware address of a network card", "A type of Apple computer", "A website name", "A password");
        add(c, "Which port does HTTPS use by default?",
                "HTTPS uses port 443.",
                "443", "80", "21", "110");
        add(c, "What does WAN stand for?",
                "A WAN covers a large area; the Internet is the biggest one.",
                "Wide Area Network", "Web Access Node", "Wireless Area Number", "World Antenna Network");
        add(c, "In which topology is every device connected to one central device?",
                "A star topology connects each device to a central switch or hub.",
                "Star", "Ring", "Bus", "Mesh");
        add(c, "Which of these is a private IPv4 address?",
                "192.168.x.x is reserved for private networks.",
                "192.168.1.10", "8.8.8.8", "1.1.1.1", "142.250.1.1");
        add(c, "Which protocol transfers files between computers?",
                "FTP (File Transfer Protocol) is made for uploading and downloading files.",
                "FTP", "DNS", "DHCP", "NTP");
        c = "Web Development";
        add(c, "What does CSS stand for?",
                "CSS means Cascading Style Sheets.",
                "Cascading Style Sheets", "Computer Style System", "Creative Site Scripts", "Colorful Style Syntax");
        add(c, "Which HTML tag creates the largest heading?",
                "<h1> is the top-level heading; <h6> is the smallest.",
                "<h1>", "<h6>", "<head>", "<title>");
        add(c, "Which HTML tag displays an image?",
                "<img> shows an image using its src attribute.",
                "<img>", "<image-file>", "<pic>", "<src>");
        add(c, "Which HTML tag creates an ordered (numbered) list?",
                "<ol> makes a numbered list; <ul> makes a bulleted one.",
                "<ol>", "<ul>", "<li>", "<dl>");
        add(c, "What is the alt attribute of an <img> tag for?",
                "alt gives text for screen readers or when the image cannot load.",
                "Alternative text describing the image", "The image width", "The image link", "The image file size");
        add(c, "Which CSS property changes the color of text?",
                "color sets the text color; background-color sets the background.",
                "color", "font-style", "text-size", "border");
        add(c, "What does HTTP stand for?",
                "HTTP is HyperText Transfer Protocol, used to load web pages.",
                "HyperText Transfer Protocol", "High Transfer Text Program", "Hyper Tool Transfer Process", "Host Text Transport Protocol");
        add(c, "Which HTTP method is normally used to submit a form to a server?",
                "POST sends data in the body of the request.",
                "POST", "CONNECT", "TRACE", "HEAD");
        add(c, "Which HTTP status code means the request was successful?",
                "200 OK means everything worked.",
                "200", "404", "500", "301");
        add(c, "Which JavaScript keyword declares a constant?",
                "const creates a variable that cannot be reassigned.",
                "const", "var", "let", "static");
        add(c, "What does URL stand for?",
                "A URL is the address of a resource on the Web.",
                "Uniform Resource Locator", "Universal Reading Link", "Unified Route Layer", "User Request Language");
        add(c, "Which HTML tag holds the visible content of a page?",
                "<body> contains everything the user sees.",
                "<body>", "<head>", "<meta>", "<title>");
        add(c, "What does responsive design mean?",
                "A responsive page changes its layout to fit phones, tablets and desktops.",
                "The layout adapts to different screen sizes", "The page loads instantly", "The page has no images", "The page only works on phones");
        add(c, "Which of these can run on a server to build web pages?",
                "PHP runs on the server; CSS and HTML are interpreted by the browser.",
                "PHP", "CSS", "HTML", "JPEG");
        add(c, "Which tag defines a table row in HTML?",
                "<tr> means table row; <td> is a cell.",
                "<tr>", "<td>", "<th>", "<row>");
        c = "Database Management";
        add(c, "What does DBMS stand for?",
                "A DBMS is software that stores, organizes and retrieves data.",
                "Database Management System", "Data Backup Memory Server", "Digital Base Media System", "Direct Binary Mapping Software");
        add(c, "Which SQL command removes rows from a table?",
                "DELETE removes rows that match a condition.",
                "DELETE", "REMOVE TABLE", "CUT", "ERASE");
        add(c, "Which SQL command changes existing data?",
                "UPDATE modifies rows that already exist.",
                "UPDATE", "INSERT", "SELECT", "CREATE");
        add(c, "What is a foreign key?",
                "A foreign key links a row to a row of another table.",
                "A column that refers to the primary key of another table", "A password for the database", "A key to lock the server room", "A copy of the whole table");
        add(c, "What is one row of a table also called?",
                "A row is a record (also called a tuple).",
                "Record", "Field", "Schema", "Index");
        add(c, "What is one column of a table also called?",
                "A column is a field or attribute.",
                "Field", "Record", "Query", "Backup");
        add(c, "Which SQL keyword sorts the results?",
                "ORDER BY sorts by one or more columns.",
                "ORDER BY", "SORT TABLE", "ARRANGE", "GROUP ONLY");
        add(c, "Which SQL keyword removes duplicate values from the result?",
                "SELECT DISTINCT returns each different value only once.",
                "DISTINCT", "UNIQUE ROWS", "SINGLE", "REMOVE");
        add(c, "Which of these is a relational database system?",
                "MySQL stores data in related tables.",
                "MySQL", "Notepad", "Paint", "VLC");
        add(c, "What does CRUD stand for?",
                "The four basic data operations: Create, Read, Update, Delete.",
                "Create, Read, Update, Delete", "Copy, Run, Upload, Download", "Connect, Retrieve, Use, Disconnect", "Compile, Render, Undo, Debug");
        add(c, "Which SQL function counts rows?",
                "COUNT() returns the number of rows.",
                "COUNT()", "TOTAL()", "NUMBER()", "ROWS()");
        add(c, "What is normalization?",
                "Normalization splits data into tables so the same fact is not stored many times.",
                "Organizing data to reduce repetition", "Making a database run faster by deleting it", "Encrypting every column", "Copying data to a new server");
        add(c, "Which SQL command creates a new table?",
                "CREATE TABLE defines a table and its columns.",
                "CREATE TABLE", "NEW TABLE", "MAKE TABLE", "ADD TABLE");
        add(c, "What does NULL mean in SQL?",
                "NULL means there is no value or the value is unknown. It is not zero.",
                "No value or unknown value", "The number zero", "An empty table", "An error message");
        add(c, "Which of these is a NoSQL database?",
                "MongoDB stores documents instead of rows and columns.",
                "MongoDB", "MySQL", "PostgreSQL", "Oracle SQL Server");
        c = "Cybersecurity";
        add(c, "What is malware?",
                "Malware is short for malicious software.",
                "Software made to harm or exploit a system", "A faster type of memory", "A program that cleans disks", "A website builder");
        add(c, "What is a computer virus?",
                "A virus attaches itself to files and spreads when they are opened.",
                "Malware that attaches to files and spreads", "A program that makes the PC faster", "A broken keyboard", "A power surge");
        add(c, "What does the padlock next to an HTTPS address mean?",
                "It means the traffic between you and the site is encrypted, not that the site is trustworthy.",
                "Traffic between you and the site is encrypted", "The site is guaranteed to be safe", "The site has no ads", "The site belongs to the government");
        add(c, "What is social engineering?",
                "It tricks people, not machines, into giving up information or access.",
                "Tricking people into giving away confidential information", "Building a social network", "Repairing computers", "Writing faster code");
        add(c, "What is encryption?",
                "Encryption scrambles data so only someone with the key can read it.",
                "Turning data into unreadable form that needs a key", "Deleting files forever", "Compressing a video", "Backing up a database");
        add(c, "What do the letters in the CIA triad stand for?",
                "Confidentiality, Integrity and Availability are the three goals of security.",
                "Confidentiality, Integrity, Availability", "Computers, Internet, Applications", "Control, Inspect, Audit", "Copy, Install, Archive");
        add(c, "What does a VPN do?",
                "A VPN encrypts your traffic and sends it through a protected tunnel.",
                "Creates an encrypted tunnel for your Internet traffic", "Makes the CPU faster", "Removes all malware", "Prints documents wirelessly");
        add(c, "What is a DDoS attack?",
                "Many devices flood a service with traffic until it cannot respond.",
                "Flooding a service with traffic so it becomes unavailable", "Stealing a password by guessing", "Sending a fake email", "Encrypting a hard disk");
        add(c, "Why should you install software updates promptly?",
                "Updates often fix security holes that attackers could use.",
                "They often fix security holes", "They always add new colors", "They make the screen larger", "They delete old files");
        add(c, "What is SQL injection?",
                "Attackers type SQL code into an input field to change what the database does.",
                "Inserting malicious SQL through an input to attack a database", "Adding a new table safely", "A method to speed up queries", "A kind of backup");
        add(c, "Which of these is an example of biometric authentication?",
                "A fingerprint is a physical trait that identifies you.",
                "Fingerprint scan", "Six-digit PIN", "Security question", "Password");
        add(c, "Why should you not reuse the same password on many websites?",
                "If one site is breached, attackers try the same password on your other accounts.",
                "One breach could expose all your accounts", "Websites forbid it", "It makes the Internet slower", "It uses more memory");
        add(c, "What is a trojan?",
                "A trojan pretends to be useful software but carries a harmful payload.",
                "Malware disguised as legitimate software", "A fast network cable", "A type of firewall", "A password manager");
        add(c, "How do regular backups help against ransomware?",
                "With a clean backup you can restore your files without paying.",
                "You can restore your files without paying", "They stop all emails", "They make the PC faster", "They encrypt the Internet");
        add(c, "What does antivirus software do?",
                "It scans files and programs and removes or blocks known malware.",
                "Detects and removes malware", "Increases battery life", "Connects to Wi-Fi", "Edits documents");
        c = "Emerging Technologies";
        add(c, "What does AI stand for?",
                "AI means Artificial Intelligence.",
                "Artificial Intelligence", "Automatic Internet", "Applied Interface", "Advanced Integration");
        add(c, "What is big data?",
                "Big data is data so large or fast that special tools are needed to analyze it.",
                "Extremely large data sets analyzed to find patterns", "A very large hard disk", "A big monitor", "A long cable");
        add(c, "What is augmented reality (AR)?",
                "AR adds digital objects on top of what you see in the real world.",
                "Digital information overlaid on the real world", "A fully virtual world seen with a headset", "A faster Wi-Fi", "A type of printer");
        add(c, "What is virtual reality (VR)?",
                "VR places you inside a computer-generated world, usually using a headset.",
                "A computer-generated environment you can feel immersed in", "A weather forecast", "A photo editing tool", "A type of spreadsheet");
        add(c, "Which of these is an example of an IoT device?",
                "A smart thermostat is a physical device connected to the Internet.",
                "Smart thermostat", "Paper notebook", "Wooden chair", "Mechanical pencil");
        add(c, "Bitcoin is a cryptocurrency built on which technology?",
                "Bitcoin records transactions on a blockchain.",
                "Blockchain", "Bluetooth", "Cloud rendering", "Fiber optics");
        add(c, "What is edge computing?",
                "Edge computing handles data near the device that produces it, not only in a faraway data center.",
                "Processing data close to where it is created", "Computing on the corner of a screen", "Using only old computers", "Printing in 3D");
        add(c, "How does 3D printing build an object?",
                "A 3D printer adds material layer by layer from a digital model.",
                "Layer by layer from a digital model", "By carving a block with a hammer", "By melting the whole object at once", "By copying a photo");
        add(c, "Quantum computers use which basic unit of information?",
                "Qubits can be in a mix of 0 and 1 at the same time.",
                "Qubit", "Pixel", "Byte only", "Packet");
        add(c, "What is a chatbot?",
                "A chatbot talks with users through text or voice.",
                "A program that holds conversations with users", "A robot that cleans floors", "A type of keyboard", "A video game");
        add(c, "What does SaaS stand for?",
                "SaaS is software you use over the Internet, like web email.",
                "Software as a Service", "System as a Server", "Storage and a Screen", "Secure as a Standard");
        add(c, "Which of these is a cloud storage service?",
                "Google Drive stores your files on servers on the Internet.",
                "Google Drive", "Notepad", "Calculator", "Paint");
        add(c, "What is deep learning?",
                "Deep learning uses neural networks with many layers to learn from data.",
                "Machine learning that uses many-layered neural networks", "Studying for a long time", "Searching in deep folders", "A type of database");
        add(c, "What is robotics?",
                "Robotics is the design, building and use of robots.",
                "The design, building and use of robots", "The study of rocks", "A kind of spreadsheet", "A way to write emails");
        add(c, "What is a smart contract?",
                "A smart contract runs automatically on a blockchain when its conditions are met.",
                "Code on a blockchain that runs when conditions are met", "A paper agreement signed by lawyers", "A phone plan", "A password rule");
    }

    private QuizBank() {
    }

    /** How many questions one round of the quiz asks. */
    public static final int ROUND = 10;

    /** A round of random questions, spread over the categories, in random order. */
    public static List<Q> pick(String[] categories) {
        Random r = new Random();
        List<List<Q>> pools = new ArrayList<>();
        for (String c : categories) {
            List<Q> pool = new ArrayList<>();
            for (Q q : ALL) {
                if (q.category.equalsIgnoreCase(c)) {
                    pool.add(q);
                }
            }
            Collections.shuffle(pool, r);
            pools.add(pool);
        }
        List<Q> out = new ArrayList<>();
        int k = 0;
        while (out.size() < ROUND) {
            boolean any = false;
            for (List<Q> pool : pools) {
                if (k < pool.size() && out.size() < ROUND) {
                    out.add(pool.get(k));
                    any = true;
                }
            }
            if (!any) {
                break;
            }
            k++;
        }
        Collections.shuffle(out, r);
        return out;
    }

    /** How many questions the bank holds in total. */
    public static int size() {
        return ALL.size();
    }

    /** The answers of a question in a random order. */
    public static List<String> shuffled(Q q) {
        List<String> a = new ArrayList<>();
        Collections.addAll(a, q.answers);
        Collections.shuffle(a, new Random());
        return a;
    }
}
