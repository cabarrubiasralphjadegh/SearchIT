#!/bin/bash
# Web version, stage 2: adds Study plan and Quiz (140 questions) to the website.
# Run it from the main folder (the one with SearchITWindow.java).
set -e
cd "$(dirname "$0")"
[ -f docs/index.html ] && [ -f docs/articles.json ] || { echo "Run this in the main folder (the docs folder is needed)"; exit 1; }

cat > docs/quiz.json <<'JSONEOF'
[
{"c":"Programming","q":"Which keyword creates a new object in Java?","why":"new allocates memory for an object and calls its constructor.","a":["new","class","this","static"]},
{"c":"Programming","q":"Which of these is NOT a primitive data type in Java?","why":"String is a class (an object type). int, boolean and char are primitives.","a":["String","int","boolean","char"]},
{"c":"Programming","q":"What is the entry point where a Java program starts running?","why":"The JVM looks for public static void main(String[] args).","a":["public static void main(String[] args)","public void start()","static int run()","class Main()"]},
{"c":"Programming","q":"Which OOP concept lets one class reuse the fields and methods of another?","why":"Inheritance: a subclass extends a superclass and gets its members.","a":["Inheritance","Encapsulation","Compilation","Recursion"]},
{"c":"Programming","q":"In Java, what is the result of 7 / 2 when both numbers are int?","why":"Integer division drops the decimal part, so 7 / 2 is 3.","a":["3","3.5","4","2"]},
{"c":"Computer Fundamentals","q":"Which part of the computer is called its \"brain\", executing instructions?","why":"The CPU (Central Processing Unit) fetches and executes instructions.","a":["CPU","Monitor","Hard drive","Power supply"]},
{"c":"Computer Fundamentals","q":"Which memory loses its contents when the power is turned off?","why":"RAM is volatile memory; storage like an SSD keeps data without power.","a":["RAM","SSD","Hard disk","ROM chip storing firmware"]},
{"c":"Computer Fundamentals","q":"How many bits are there in one byte?","why":"A byte is a group of 8 bits.","a":["8","4","16","10"]},
{"c":"Computer Fundamentals","q":"Which of these is system software?","why":"An operating system, such as Windows or Linux, manages the hardware and other programs.","a":["An operating system","A word processor","A video game","A web page"]},
{"c":"Computer Fundamentals","q":"What is the binary number 101 in decimal?","why":"1x4 + 0x2 + 1x1 = 5.","a":["5","3","6","101"]},
{"c":"Networking","q":"What does the \"IP\" in IP address stand for?","why":"IP means Internet Protocol, the addressing system of the Internet.","a":["Internet Protocol","Internal Program","Input Port","Information Packet"]},
{"c":"Networking","q":"Which device forwards data between different networks?","why":"A router reads the destination IP address and sends packets toward it.","a":["Router","Keyboard","Monitor","Webcam"]},
{"c":"Networking","q":"How many layers does the OSI model have?","why":"The OSI model has 7 layers, from Physical up to Application.","a":["7","4","5","9"]},
{"c":"Networking","q":"Which port does plain HTTP use by default?","why":"HTTP uses port 80. HTTPS uses 443, SSH uses 22.","a":["80","443","22","25"]},
{"c":"Networking","q":"Which protocol is used to browse websites securely?","why":"HTTPS is HTTP protected by TLS encryption.","a":["HTTPS","FTP","SMTP","DHCP"]},
{"c":"Web Development","q":"What does HTML stand for?","why":"HyperText Markup Language describes the structure of a web page.","a":["HyperText Markup Language","High Tech Modern Language","Home Tool Markup Language","Hyperlink Machine Language"]},
{"c":"Web Development","q":"Which language is used to style a web page (colors, spacing, fonts)?","why":"CSS (Cascading Style Sheets) controls how HTML elements look.","a":["CSS","SQL","Java","XML"]},
{"c":"Web Development","q":"Which HTML tag creates a hyperlink?","why":"The <a> (anchor) tag with an href attribute makes a link.","a":["<a>","<p>","<img>","<div>"]},
{"c":"Web Development","q":"Which language makes web pages interactive inside the browser?","why":"JavaScript runs in the browser and reacts to clicks, typing and more.","a":["JavaScript","HTML","CSS","SQL"]},
{"c":"Web Development","q":"What does the HTTP status code 404 mean?","why":"404 means the server could not find the requested page.","a":["Not Found","Server Error","Forbidden","OK"]},
{"c":"Database Management","q":"What does SQL stand for?","why":"SQL is the Structured Query Language used to work with relational databases.","a":["Structured Query Language","Simple Question Logic","System Quality Level","Sequential Query List"]},
{"c":"Database Management","q":"Which SQL command retrieves data from a table?","why":"SELECT reads rows from one or more tables.","a":["SELECT","INSERT","DROP","UPDATE"]},
{"c":"Database Management","q":"What does a primary key do?","why":"A primary key uniquely identifies each row, so no two rows share it.","a":["Uniquely identifies each row in a table","Encrypts the table","Deletes duplicate tables","Sorts the table alphabetically"]},
{"c":"Database Management","q":"Which SQL clause filters rows by a condition?","why":"WHERE keeps only the rows that match the condition.","a":["WHERE","ORDER BY","GROUP","VALUES"]},
{"c":"Database Management","q":"Which SQL command adds a new row to a table?","why":"INSERT INTO adds a new record.","a":["INSERT","SELECT","ALTER","TRUNCATE"]},
{"c":"Cybersecurity","q":"Which of these is the strongest password?","why":"Long, random passwords mixing letters, numbers and symbols are hardest to guess.","a":["Tr!9#vQ2$mLp7","password123","12345678","myname2004"]},
{"c":"Cybersecurity","q":"What is phishing?","why":"Phishing uses fake emails or sites to trick people into giving away private data.","a":["A fake message or site that tricks you into revealing information","A program that speeds up the Internet","A way to back up files","A type of firewall"]},
{"c":"Cybersecurity","q":"What does a firewall do?","why":"A firewall monitors network traffic and blocks what its rules do not allow.","a":["Filters incoming and outgoing network traffic","Repairs corrupted files","Makes the screen brighter","Stores passwords in plain text"]},
{"c":"Cybersecurity","q":"What does two-factor authentication (2FA) add to a login?","why":"A second proof of identity, such as a code sent to your phone.","a":["A second proof of identity besides the password","A longer username","A faster Internet connection","A free antivirus"]},
{"c":"Cybersecurity","q":"Which malware encrypts your files and demands payment to unlock them?","why":"Ransomware locks files and asks for a ransom.","a":["Ransomware","Spyware","Adware","A browser cookie"]},
{"c":"Emerging Technologies","q":"Which technology stores records in linked blocks that are very hard to alter?","why":"A blockchain chains blocks together using cryptographic hashes.","a":["Blockchain","Spreadsheet","Bluetooth","Defragmentation"]},
{"c":"Emerging Technologies","q":"What does the Internet of Things (IoT) mean?","why":"IoT connects everyday physical devices, like sensors and appliances, to the Internet.","a":["Everyday physical devices connected to the Internet","A faster type of Wi-Fi","A social media website","A programming language"]},
{"c":"Emerging Technologies","q":"What is cloud computing?","why":"Cloud computing delivers servers, storage and software over the Internet on demand.","a":["Using computing services over the Internet instead of only local machines","Predicting the weather with computers","Storing data only on a USB drive","A type of screen"]},
{"c":"Emerging Technologies","q":"What is machine learning?","why":"Machine learning lets a system learn patterns from data instead of being told every rule.","a":["Systems that learn patterns from data","Repairing broken machines","Typing faster on a keyboard","Cooling a computer"]},
{"c":"Emerging Technologies","q":"What is the main benefit of 5G over 4G?","why":"5G offers higher speed and lower delay (latency).","a":["Higher speed and lower latency","It needs no towers","It works without any signal","It makes phones heavier"]},
{"c":"Programming","q":"Which symbol ends most statements in Java?","why":"Every simple Java statement ends with a semicolon.","a":[";",":",".",","]},
{"c":"Programming","q":"Which loop always runs its body at least once?","why":"A do-while loop checks its condition after running the body.","a":["do-while","while","for","for-each"]},
{"c":"Programming","q":"What does the static keyword mean for a method?","why":"A static method belongs to the class itself, so you can call it without creating an object.","a":["It belongs to the class, not to an object","It can never be called","It runs only once at startup","It hides the method from other classes"]},
{"c":"Programming","q":"Which keyword makes a class inherit from another class in Java?","why":"A subclass is declared with extends.","a":["extends","implements","inherits","import"]},
{"c":"Programming","q":"What is the index of the first element of a Java array?","why":"Java arrays are zero-based, so the first element is at index 0.","a":["0","1","-1","It depends on the array"]},
{"c":"Programming","q":"Which data type stores only true or false?","why":"boolean has exactly two values: true and false.","a":["boolean","int","char","String"]},
{"c":"Programming","q":"What does the return statement do in a method?","why":"return ends the method and sends a value back to the code that called it.","a":["Ends the method and sends a value back","Starts a new thread","Prints text on the screen","Deletes the method"]},
{"c":"Programming","q":"Which operator compares two int values for equality in Java?","why":"== compares values; a single = assigns a value.","a":["==","=","!=","=>"]},
{"c":"Programming","q":"What is a constructor?","why":"A constructor has the same name as its class and runs when an object is created.","a":["A special method that runs when an object is created","A loop that builds arrays","A tool that compiles code","A type of variable"]},
{"c":"Programming","q":"Which of these correctly declares an int variable named age?","why":"The type comes first, then the name, then an optional value.","a":["int age = 20;","age int = 20;","integer age = 20;","int = age 20;"]},
{"c":"Programming","q":"What does System.out.println(\"Hi\") do?","why":"It prints the text to the console and then moves to a new line.","a":["Prints Hi and moves to a new line","Reads text from the keyboard","Saves Hi to a file","Compiles the program"]},
{"c":"Programming","q":"Which keyword starts a block of code that may throw an exception?","why":"try is followed by catch blocks that handle the errors.","a":["try","final","super","void"]},
{"c":"Programming","q":"What is the file extension of compiled Java bytecode?","why":"javac turns a .java file into a .class file for the JVM.","a":[".class",".java",".exe",".txt"]},
{"c":"Programming","q":"Which command compiles a Java source file?","why":"javac is the Java compiler.","a":["javac","java","jar","jshell"]},
{"c":"Programming","q":"What does the private access modifier do?","why":"A private member can be used only inside its own class.","a":["Allows access only inside the same class","Allows access from anywhere","Allows access only in the same folder","Deletes the member after use"]},
{"c":"Computer Fundamentals","q":"What does CPU stand for?","why":"CPU means Central Processing Unit.","a":["Central Processing Unit","Computer Power Unit","Central Program Utility","Core Processing Update"]},
{"c":"Computer Fundamentals","q":"Which of these is an input device?","why":"A keyboard sends data into the computer.","a":["Keyboard","Printer","Monitor","Speaker"]},
{"c":"Computer Fundamentals","q":"Which of these is an output device?","why":"A printer takes data from the computer and produces it on paper.","a":["Printer","Mouse","Scanner","Microphone"]},
{"c":"Computer Fundamentals","q":"What does RAM stand for?","why":"RAM means Random Access Memory.","a":["Random Access Memory","Read Active Memory","Rapid Application Module","Run Allocation Memory"]},
{"c":"Computer Fundamentals","q":"Which unit is the largest?","why":"1 GB is larger than 1 MB, 1 KB and 1 byte.","a":["Gigabyte (GB)","Megabyte (MB)","Kilobyte (KB)","Byte"]},
{"c":"Computer Fundamentals","q":"What is the main job of an operating system?","why":"The OS manages the hardware and lets programs run.","a":["Manage hardware and run programs","Browse the Internet","Edit photos","Protect against all viruses"]},
{"c":"Computer Fundamentals","q":"Which of these is an operating system?","why":"Linux is an operating system; the others are applications.","a":["Linux","Chrome","Excel","Photoshop"]},
{"c":"Computer Fundamentals","q":"What does GUI stand for?","why":"GUI means Graphical User Interface: windows, icons and buttons.","a":["Graphical User Interface","General Utility Interface","Graphic Unit Input","Global User Instruction"]},
{"c":"Computer Fundamentals","q":"Which number system uses only the digits 0 and 1?","why":"Computers store data in binary, base 2.","a":["Binary","Decimal","Hexadecimal","Octal"]},
{"c":"Computer Fundamentals","q":"Which storage device has no moving parts?","why":"An SSD stores data in flash memory chips.","a":["SSD","Hard disk drive","Floppy disk","CD-ROM"]},
{"c":"Computer Fundamentals","q":"What is firmware?","why":"Firmware is software stored on a hardware device to control it.","a":["Software stored on a hardware device that controls it","A type of wall","A program that edits videos","A fast Internet plan"]},
{"c":"Computer Fundamentals","q":"Which component holds the CPU and connects the parts of a computer?","why":"The motherboard is the main circuit board.","a":["Motherboard","Power cable","Heat sink","Webcam"]},
{"c":"Computer Fundamentals","q":"What is the decimal value of the hexadecimal digit F?","why":"Hexadecimal digits go 0-9 then A=10 up to F=15.","a":["15","6","10","16"]},
{"c":"Computer Fundamentals","q":"Which of these is an image file extension?","why":".jpg is a common compressed image format.","a":[".jpg",".mp3",".docx",".zip"]},
{"c":"Computer Fundamentals","q":"How does an operating system organize your documents on a disk?","why":"Files are organized in folders (directories).","a":["Into files and folders","Registers","Pixels","Packets"]},
{"c":"Networking","q":"What does LAN stand for?","why":"A LAN is a network in a small area, like a home or a school.","a":["Local Area Network","Large Access Node","Linked Area Number","Long Antenna Network"]},
{"c":"Networking","q":"What does DNS do?","why":"DNS turns a name like example.com into an IP address.","a":["Translates domain names into IP addresses","Encrypts your emails","Cools the router","Blocks all advertisements"]},
{"c":"Networking","q":"What does DHCP do?","why":"DHCP gives devices an IP address automatically when they join a network.","a":["Automatically assigns IP addresses to devices","Stores web pages","Scans for viruses","Sends email"]},
{"c":"Networking","q":"How many bits long is an IPv4 address?","why":"IPv4 addresses have 32 bits, written as four numbers from 0 to 255.","a":["32","16","64","128"]},
{"c":"Networking","q":"Which is the lowest layer of the OSI model?","why":"Layer 1, the Physical layer, deals with cables and signals.","a":["Physical","Application","Transport","Network"]},
{"c":"Networking","q":"Which protocol is used to send email?","why":"SMTP (Simple Mail Transfer Protocol) sends mail between servers.","a":["SMTP","HTTP","FTP","SSH"]},
{"c":"Networking","q":"Which device connects computers in the same LAN and forwards data by MAC address?","why":"A switch learns MAC addresses and sends frames to the right port.","a":["Switch","Modem antenna","Speaker","Projector"]},
{"c":"Networking","q":"What does the ping command test?","why":"ping shows whether another host replies and how long it takes.","a":["Whether a host is reachable and how fast it replies","How much storage a disk has","The color of a monitor","The speed of the CPU"]},
{"c":"Networking","q":"Which transport protocol is connection-oriented and reliable?","why":"TCP sets up a connection and makes sure data arrives in order.","a":["TCP","UDP","ARP","ICMP"]},
{"c":"Networking","q":"What is a MAC address?","why":"A MAC address is the hardware address of a network interface card.","a":["The hardware address of a network card","A type of Apple computer","A website name","A password"]},
{"c":"Networking","q":"Which port does HTTPS use by default?","why":"HTTPS uses port 443.","a":["443","80","21","110"]},
{"c":"Networking","q":"What does WAN stand for?","why":"A WAN covers a large area; the Internet is the biggest one.","a":["Wide Area Network","Web Access Node","Wireless Area Number","World Antenna Network"]},
{"c":"Networking","q":"In which topology is every device connected to one central device?","why":"A star topology connects each device to a central switch or hub.","a":["Star","Ring","Bus","Mesh"]},
{"c":"Networking","q":"Which of these is a private IPv4 address?","why":"192.168.x.x is reserved for private networks.","a":["192.168.1.10","8.8.8.8","1.1.1.1","142.250.1.1"]},
{"c":"Networking","q":"Which protocol transfers files between computers?","why":"FTP (File Transfer Protocol) is made for uploading and downloading files.","a":["FTP","DNS","DHCP","NTP"]},
{"c":"Web Development","q":"What does CSS stand for?","why":"CSS means Cascading Style Sheets.","a":["Cascading Style Sheets","Computer Style System","Creative Site Scripts","Colorful Style Syntax"]},
{"c":"Web Development","q":"Which HTML tag creates the largest heading?","why":"<h1> is the top-level heading; <h6> is the smallest.","a":["<h1>","<h6>","<head>","<title>"]},
{"c":"Web Development","q":"Which HTML tag displays an image?","why":"<img> shows an image using its src attribute.","a":["<img>","<image-file>","<pic>","<src>"]},
{"c":"Web Development","q":"Which HTML tag creates an ordered (numbered) list?","why":"<ol> makes a numbered list; <ul> makes a bulleted one.","a":["<ol>","<ul>","<li>","<dl>"]},
{"c":"Web Development","q":"What is the alt attribute of an <img> tag for?","why":"alt gives text for screen readers or when the image cannot load.","a":["Alternative text describing the image","The image width","The image link","The image file size"]},
{"c":"Web Development","q":"Which CSS property changes the color of text?","why":"color sets the text color; background-color sets the background.","a":["color","font-style","text-size","border"]},
{"c":"Web Development","q":"What does HTTP stand for?","why":"HTTP is HyperText Transfer Protocol, used to load web pages.","a":["HyperText Transfer Protocol","High Transfer Text Program","Hyper Tool Transfer Process","Host Text Transport Protocol"]},
{"c":"Web Development","q":"Which HTTP method is normally used to submit a form to a server?","why":"POST sends data in the body of the request.","a":["POST","CONNECT","TRACE","HEAD"]},
{"c":"Web Development","q":"Which HTTP status code means the request was successful?","why":"200 OK means everything worked.","a":["200","404","500","301"]},
{"c":"Web Development","q":"Which JavaScript keyword declares a constant?","why":"const creates a variable that cannot be reassigned.","a":["const","var","let","static"]},
{"c":"Web Development","q":"What does URL stand for?","why":"A URL is the address of a resource on the Web.","a":["Uniform Resource Locator","Universal Reading Link","Unified Route Layer","User Request Language"]},
{"c":"Web Development","q":"Which HTML tag holds the visible content of a page?","why":"<body> contains everything the user sees.","a":["<body>","<head>","<meta>","<title>"]},
{"c":"Web Development","q":"What does responsive design mean?","why":"A responsive page changes its layout to fit phones, tablets and desktops.","a":["The layout adapts to different screen sizes","The page loads instantly","The page has no images","The page only works on phones"]},
{"c":"Web Development","q":"Which of these can run on a server to build web pages?","why":"PHP runs on the server; CSS and HTML are interpreted by the browser.","a":["PHP","CSS","HTML","JPEG"]},
{"c":"Web Development","q":"Which tag defines a table row in HTML?","why":"<tr> means table row; <td> is a cell.","a":["<tr>","<td>","<th>","<row>"]},
{"c":"Database Management","q":"What does DBMS stand for?","why":"A DBMS is software that stores, organizes and retrieves data.","a":["Database Management System","Data Backup Memory Server","Digital Base Media System","Direct Binary Mapping Software"]},
{"c":"Database Management","q":"Which SQL command removes rows from a table?","why":"DELETE removes rows that match a condition.","a":["DELETE","REMOVE TABLE","CUT","ERASE"]},
{"c":"Database Management","q":"Which SQL command changes existing data?","why":"UPDATE modifies rows that already exist.","a":["UPDATE","INSERT","SELECT","CREATE"]},
{"c":"Database Management","q":"What is a foreign key?","why":"A foreign key links a row to a row of another table.","a":["A column that refers to the primary key of another table","A password for the database","A key to lock the server room","A copy of the whole table"]},
{"c":"Database Management","q":"What is one row of a table also called?","why":"A row is a record (also called a tuple).","a":["Record","Field","Schema","Index"]},
{"c":"Database Management","q":"What is one column of a table also called?","why":"A column is a field or attribute.","a":["Field","Record","Query","Backup"]},
{"c":"Database Management","q":"Which SQL keyword sorts the results?","why":"ORDER BY sorts by one or more columns.","a":["ORDER BY","SORT TABLE","ARRANGE","GROUP ONLY"]},
{"c":"Database Management","q":"Which SQL keyword removes duplicate values from the result?","why":"SELECT DISTINCT returns each different value only once.","a":["DISTINCT","UNIQUE ROWS","SINGLE","REMOVE"]},
{"c":"Database Management","q":"Which of these is a relational database system?","why":"MySQL stores data in related tables.","a":["MySQL","Notepad","Paint","VLC"]},
{"c":"Database Management","q":"What does CRUD stand for?","why":"The four basic data operations: Create, Read, Update, Delete.","a":["Create, Read, Update, Delete","Copy, Run, Upload, Download","Connect, Retrieve, Use, Disconnect","Compile, Render, Undo, Debug"]},
{"c":"Database Management","q":"Which SQL function counts rows?","why":"COUNT() returns the number of rows.","a":["COUNT()","TOTAL()","NUMBER()","ROWS()"]},
{"c":"Database Management","q":"What is normalization?","why":"Normalization splits data into tables so the same fact is not stored many times.","a":["Organizing data to reduce repetition","Making a database run faster by deleting it","Encrypting every column","Copying data to a new server"]},
{"c":"Database Management","q":"Which SQL command creates a new table?","why":"CREATE TABLE defines a table and its columns.","a":["CREATE TABLE","NEW TABLE","MAKE TABLE","ADD TABLE"]},
{"c":"Database Management","q":"What does NULL mean in SQL?","why":"NULL means there is no value or the value is unknown. It is not zero.","a":["No value or unknown value","The number zero","An empty table","An error message"]},
{"c":"Database Management","q":"Which of these is a NoSQL database?","why":"MongoDB stores documents instead of rows and columns.","a":["MongoDB","MySQL","PostgreSQL","Oracle SQL Server"]},
{"c":"Cybersecurity","q":"What is malware?","why":"Malware is short for malicious software.","a":["Software made to harm or exploit a system","A faster type of memory","A program that cleans disks","A website builder"]},
{"c":"Cybersecurity","q":"What is a computer virus?","why":"A virus attaches itself to files and spreads when they are opened.","a":["Malware that attaches to files and spreads","A program that makes the PC faster","A broken keyboard","A power surge"]},
{"c":"Cybersecurity","q":"What does the padlock next to an HTTPS address mean?","why":"It means the traffic between you and the site is encrypted, not that the site is trustworthy.","a":["Traffic between you and the site is encrypted","The site is guaranteed to be safe","The site has no ads","The site belongs to the government"]},
{"c":"Cybersecurity","q":"What is social engineering?","why":"It tricks people, not machines, into giving up information or access.","a":["Tricking people into giving away confidential information","Building a social network","Repairing computers","Writing faster code"]},
{"c":"Cybersecurity","q":"What is encryption?","why":"Encryption scrambles data so only someone with the key can read it.","a":["Turning data into unreadable form that needs a key","Deleting files forever","Compressing a video","Backing up a database"]},
{"c":"Cybersecurity","q":"What do the letters in the CIA triad stand for?","why":"Confidentiality, Integrity and Availability are the three goals of security.","a":["Confidentiality, Integrity, Availability","Computers, Internet, Applications","Control, Inspect, Audit","Copy, Install, Archive"]},
{"c":"Cybersecurity","q":"What does a VPN do?","why":"A VPN encrypts your traffic and sends it through a protected tunnel.","a":["Creates an encrypted tunnel for your Internet traffic","Makes the CPU faster","Removes all malware","Prints documents wirelessly"]},
{"c":"Cybersecurity","q":"What is a DDoS attack?","why":"Many devices flood a service with traffic until it cannot respond.","a":["Flooding a service with traffic so it becomes unavailable","Stealing a password by guessing","Sending a fake email","Encrypting a hard disk"]},
{"c":"Cybersecurity","q":"Why should you install software updates promptly?","why":"Updates often fix security holes that attackers could use.","a":["They often fix security holes","They always add new colors","They make the screen larger","They delete old files"]},
{"c":"Cybersecurity","q":"What is SQL injection?","why":"Attackers type SQL code into an input field to change what the database does.","a":["Inserting malicious SQL through an input to attack a database","Adding a new table safely","A method to speed up queries","A kind of backup"]},
{"c":"Cybersecurity","q":"Which of these is an example of biometric authentication?","why":"A fingerprint is a physical trait that identifies you.","a":["Fingerprint scan","Six-digit PIN","Security question","Password"]},
{"c":"Cybersecurity","q":"Why should you not reuse the same password on many websites?","why":"If one site is breached, attackers try the same password on your other accounts.","a":["One breach could expose all your accounts","Websites forbid it","It makes the Internet slower","It uses more memory"]},
{"c":"Cybersecurity","q":"What is a trojan?","why":"A trojan pretends to be useful software but carries a harmful payload.","a":["Malware disguised as legitimate software","A fast network cable","A type of firewall","A password manager"]},
{"c":"Cybersecurity","q":"How do regular backups help against ransomware?","why":"With a clean backup you can restore your files without paying.","a":["You can restore your files without paying","They stop all emails","They make the PC faster","They encrypt the Internet"]},
{"c":"Cybersecurity","q":"What does antivirus software do?","why":"It scans files and programs and removes or blocks known malware.","a":["Detects and removes malware","Increases battery life","Connects to Wi-Fi","Edits documents"]},
{"c":"Emerging Technologies","q":"What does AI stand for?","why":"AI means Artificial Intelligence.","a":["Artificial Intelligence","Automatic Internet","Applied Interface","Advanced Integration"]},
{"c":"Emerging Technologies","q":"What is big data?","why":"Big data is data so large or fast that special tools are needed to analyze it.","a":["Extremely large data sets analyzed to find patterns","A very large hard disk","A big monitor","A long cable"]},
{"c":"Emerging Technologies","q":"What is augmented reality (AR)?","why":"AR adds digital objects on top of what you see in the real world.","a":["Digital information overlaid on the real world","A fully virtual world seen with a headset","A faster Wi-Fi","A type of printer"]},
{"c":"Emerging Technologies","q":"What is virtual reality (VR)?","why":"VR places you inside a computer-generated world, usually using a headset.","a":["A computer-generated environment you can feel immersed in","A weather forecast","A photo editing tool","A type of spreadsheet"]},
{"c":"Emerging Technologies","q":"Which of these is an example of an IoT device?","why":"A smart thermostat is a physical device connected to the Internet.","a":["Smart thermostat","Paper notebook","Wooden chair","Mechanical pencil"]},
{"c":"Emerging Technologies","q":"Bitcoin is a cryptocurrency built on which technology?","why":"Bitcoin records transactions on a blockchain.","a":["Blockchain","Bluetooth","Cloud rendering","Fiber optics"]},
{"c":"Emerging Technologies","q":"What is edge computing?","why":"Edge computing handles data near the device that produces it, not only in a faraway data center.","a":["Processing data close to where it is created","Computing on the corner of a screen","Using only old computers","Printing in 3D"]},
{"c":"Emerging Technologies","q":"How does 3D printing build an object?","why":"A 3D printer adds material layer by layer from a digital model.","a":["Layer by layer from a digital model","By carving a block with a hammer","By melting the whole object at once","By copying a photo"]},
{"c":"Emerging Technologies","q":"Quantum computers use which basic unit of information?","why":"Qubits can be in a mix of 0 and 1 at the same time.","a":["Qubit","Pixel","Byte only","Packet"]},
{"c":"Emerging Technologies","q":"What is a chatbot?","why":"A chatbot talks with users through text or voice.","a":["A program that holds conversations with users","A robot that cleans floors","A type of keyboard","A video game"]},
{"c":"Emerging Technologies","q":"What does SaaS stand for?","why":"SaaS is software you use over the Internet, like web email.","a":["Software as a Service","System as a Server","Storage and a Screen","Secure as a Standard"]},
{"c":"Emerging Technologies","q":"Which of these is a cloud storage service?","why":"Google Drive stores your files on servers on the Internet.","a":["Google Drive","Notepad","Calculator","Paint"]},
{"c":"Emerging Technologies","q":"What is deep learning?","why":"Deep learning uses neural networks with many layers to learn from data.","a":["Machine learning that uses many-layered neural networks","Studying for a long time","Searching in deep folders","A type of database"]},
{"c":"Emerging Technologies","q":"What is robotics?","why":"Robotics is the design, building and use of robots.","a":["The design, building and use of robots","The study of rocks","A kind of spreadsheet","A way to write emails"]},
{"c":"Emerging Technologies","q":"What is a smart contract?","why":"A smart contract runs automatically on a blockchain when its conditions are met.","a":["Code on a blockchain that runs when conditions are met","A paper agreement signed by lawyers","A phone plan","A password rule"]}
]
JSONEOF

cat > docs/index.html <<'HTMLEOF'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="theme-color" content="#050816">
<title>Search IT | A Java-Based IT Learning and Resource Discovery Platform</title>
<meta name="description" content="Search IT is a Java-based IT learning platform with 37 articles in 7 categories (programming, networking, cybersecurity, databases, web development and more), a study plan, progress tracking and a 140-question quiz. Free for desktop, Android and the web.">
<link rel="canonical" href="https://cabarrubiasralphjadegh.github.io/SearchIT/">
<meta property="og:type" content="website">
<meta property="og:site_name" content="Search IT">
<meta property="og:title" content="Search IT | A Java-Based IT Learning and Resource Discovery Platform">
<meta property="og:description" content="Search IT is a Java-based IT learning platform with 37 articles in 7 categories (programming, networking, cybersecurity, databases, web development and more), a study plan, progress tracking and a 140-question quiz. Free for desktop, Android and the web.">
<meta property="og:url" content="https://cabarrubiasralphjadegh.github.io/SearchIT/">
<meta property="og:image" content="https://cabarrubiasralphjadegh.github.io/SearchIT/icon-512.png">
<meta name="twitter:card" content="summary">
<link rel="manifest" href="manifest.json">
<link rel="icon" href="icon.svg" type="image/svg+xml">
<link rel="preload" href="fonts/Audiowide-Regular.ttf" as="font" type="font/ttf" crossorigin>
<link rel="preload" href="fonts/Rajdhani-Medium.ttf" as="font" type="font/ttf" crossorigin>
<link rel="preload" href="fonts/Rajdhani-Bold.ttf" as="font" type="font/ttf" crossorigin>
<style>
@font-face { font-family: "Audiowide"; src: url("fonts/Audiowide-Regular.ttf") format("truetype"); font-display: swap; }
@font-face { font-family: "Rajdhani"; src: url("fonts/Rajdhani-Medium.ttf") format("truetype"); font-weight: 500; font-display: swap; }
@font-face { font-family: "Rajdhani"; src: url("fonts/Rajdhani-Bold.ttf") format("truetype"); font-weight: 700; font-display: swap; }

:root {
  --bg: #050816; --panel: rgba(16, 27, 51, .78); --line: rgba(56, 189, 248, .35);
  --text: #e2e8f0; --muted: #aab6cc; --cyan: #38bdf8; --violet: #8b5cf6; --lav: #a78bfa;
  --head: "Audiowide", "Trebuchet MS", sans-serif; --body: "Rajdhani", "Segoe UI", sans-serif;
}
* { box-sizing: border-box; -webkit-tap-highlight-color: transparent; }
html, body { margin: 0; }
body {
  min-height: 100vh; color: var(--text); font-family: var(--body); font-weight: 500; font-size: 18px; line-height: 1.5;
  background:
    radial-gradient(60vmax 60vmax at 85% -10%, rgba(139, 92, 246, .35), transparent 60%),
    radial-gradient(50vmax 50vmax at -10% 30%, rgba(37, 99, 235, .30), transparent 60%),
    linear-gradient(180deg, #050816, #0e0726);
  background-attachment: fixed;
  padding-bottom: env(safe-area-inset-bottom);
}
body::before { /* grid */
  content: ""; position: fixed; inset: 0; pointer-events: none; z-index: 0;
  background-image: linear-gradient(rgba(56,189,248,.07) 1px, transparent 1px), linear-gradient(90deg, rgba(56,189,248,.07) 1px, transparent 1px);
  background-size: 44px 44px;
}
body::after { /* scanning light */
  content: ""; position: fixed; left: 0; right: 0; height: 120px; top: -120px; pointer-events: none; z-index: 0;
  background: linear-gradient(180deg, transparent, rgba(56,189,248,.10), transparent);
  animation: scan 9s linear infinite;
}
@keyframes scan { to { transform: translateY(calc(100vh + 240px)); } }
@keyframes rise { from { opacity: 0; transform: translateY(14px); } to { opacity: 1; transform: none; } }
@keyframes pulse { 50% { box-shadow: 0 0 0 6px rgba(56,189,248,.12), 0 0 22px rgba(56,189,248,.45); } }

a { color: var(--cyan); }
button { font: inherit; cursor: pointer; }
.searchwrap { position: relative; flex: 1 1 100%; min-width: 0; }
@media (min-width: 640px) { .searchwrap { flex: 1 1 260px; } }
.search {
  display: flex; align-items: center; background: rgba(11, 19, 38, .9); border: 1.5px solid rgba(56,189,248,.45);
  border-radius: 999px; padding: 4px 4px 4px 16px; transition: box-shadow .2s, border-color .2s;
}
.search:focus-within { border-color: var(--cyan); box-shadow: 0 0 0 4px rgba(56,189,248,.14), 0 0 24px rgba(56,189,248,.3); }
.search input { flex: 1; width: 100%; min-width: 0; background: none; border: 0; outline: 0; color: var(--text); font: inherit; font-size: 17px; padding: 8px 4px; }
.search input::placeholder { color: #7f8ea8; }
button { font: inherit; cursor: pointer; }
.go {
  border: 0; border-radius: 999px; padding: 9px 18px; color: #fff; font-family: var(--head); font-size: 12px; letter-spacing: .08em;
  background: linear-gradient(90deg, #2563eb, #8b5cf6); box-shadow: 0 0 16px rgba(99,102,241,.5);
}
.sugg {
  display: none; position: absolute; left: 0; right: 0; top: calc(100% + 8px); z-index: 30; overflow: hidden;
  background: #0e1830; border: 1px solid var(--cyan); border-radius: 16px; box-shadow: 0 12px 40px rgba(0,0,0,.6);
}
.sugg.open { display: block; }
.sugg button { display: block; width: 100%; text-align: left; background: none; border: 0; color: var(--text); padding: 12px 16px; font-weight: 700; }
.sugg button span { color: var(--muted); font-weight: 500; }
.sugg button:hover, .sugg button.on { background: #2563eb; }
@media (prefers-reduced-motion: reduce) { *, body::after { animation: none !important; transition: none !important; } }
html { background: #050816; }
/* ---------- app shell (same look as the desktop app) ---------- */
:root { --panel2: rgba(255,255,255,.055); --edge: rgba(255,255,255,.14); --side-w: 252px; }
[hidden] { display: none !important; }
body.reduce *, body.reduce *::before, body.reduce *::after { animation: none !important; transition: none !important; }
body.reduce::after { display: none; }
.app { position: relative; z-index: 1; min-height: 100vh; }
.top { position: sticky; top: 0; z-index: 40; display: flex; align-items: center; gap: 16px; padding: calc(12px + env(safe-area-inset-top)) 22px 12px; background: rgba(5,8,22,.78); backdrop-filter: blur(12px); }
.brand { display: flex; align-items: center; gap: 12px; text-decoration: none; color: #fff; flex: none; }
.brand img { width: 38px; height: 38px; }
.brand b { font-family: var(--head); font-weight: 400; font-size: 22px; letter-spacing: .06em; }
.brand b i { font-style: normal; color: #0b1226; background: linear-gradient(90deg, #38bdf8, #8b5cf6); padding: 0 8px; border-radius: 8px; margin-left: 4px; }
.searchwrap { position: relative; flex: 1 1 380px; max-width: 560px; min-width: 0; }
.top .avatar { margin-left: auto; flex: none; width: 46px; height: 46px; border-radius: 50%; border: 2px solid rgba(255,255,255,.55); color: #fff; font-family: var(--head); font-size: 18px; background: linear-gradient(135deg, #fb923c, #ec4899 60%, #8b5cf6); box-shadow: 0 0 16px rgba(236,72,153,.4); }
.menu-btn { display: none; flex: none; width: 44px; height: 44px; border-radius: 14px; border: 1.5px solid var(--edge); background: var(--panel2); color: var(--text); padding: 0; align-items: center; justify-content: center; }
.shell { display: flex; align-items: flex-start; gap: 22px; padding: 6px 22px 26px; max-width: 1760px; margin: 0 auto; }
.side { position: sticky; top: 84px; flex: none; width: var(--side-w); height: calc(100vh - 106px); min-height: 560px; display: flex; flex-direction: column; padding: 14px; border-radius: 30px; border: 1.5px solid var(--edge); background: linear-gradient(160deg, rgba(31,48,90,.72), rgba(12,18,40,.82)); box-shadow: 0 0 34px rgba(56,189,248,.10); overflow-y: auto; }
.nav { display: flex; flex-direction: column; gap: 6px; }
.nav button { display: flex; align-items: center; gap: 14px; width: 100%; padding: 0 16px; height: 46px; border-radius: 18px; border: 0; background: transparent; color: #e8f0ff; font-family: var(--head); font-size: 14px; letter-spacing: .04em; text-align: left; transition: background .25s, transform .2s; }
.nav button:hover { background: rgba(255,255,255,.09); }
.nav button.on { color: #fff; background: linear-gradient(90deg, #2a9dff, #1260e6); box-shadow: 0 0 22px rgba(42,157,255,.45); }
.nav button svg { flex: none; }
.nav hr { width: calc(100% - 20px); margin: 8px 10px; border: 0; border-top: 1px solid rgba(255,255,255,.16); }
.side .grow { flex: 1; }
.quote { margin: 14px 4px 10px; padding: 14px 10px; text-align: center; border-radius: 18px; border: 1px solid var(--edge); background: rgba(255,255,255,.05); font-style: italic; font-weight: 700; font-size: 16px; color: #e8f0ff; }
.ver { color: var(--muted); font-size: 12px; letter-spacing: .1em; display: flex; align-items: center; gap: 8px; padding: 0 8px; }
.ver::before { content: ""; width: 8px; height: 8px; border-radius: 50%; background: #38bdf8; }
#view { flex: 1; min-width: 0; padding: 0; margin: 0; max-width: none; }
.page { animation: pageIn .5s cubic-bezier(.2,.7,.2,1) both; }
@keyframes pageIn { from { opacity: 0; transform: translateX(34px); } to { opacity: 1; transform: none; } }
.rise { animation: rise .55s cubic-bezier(.2,.7,.2,1) both; animation-delay: calc(var(--i, 0) * 70ms); }

.glass { border: 1.5px solid var(--edge); border-radius: 26px; padding: 20px 22px; background: linear-gradient(160deg, rgba(36,52,96,.55), rgba(14,20,44,.72)); box-shadow: 0 0 30px rgba(56,189,248,.08); }
.kick { font-family: var(--head); font-size: 12px; letter-spacing: .22em; color: var(--c, var(--cyan)); margin: 0 0 12px; }
.stack { display: grid; gap: 16px; }
.banner { display: flex; align-items: center; gap: 28px; padding: 24px 30px; --c: #38bdf8; }
.banner .mark { flex: none; width: 128px; height: 128px; }
.banner .txt { min-width: 0; }
.banner h1 { margin: 2px 0 6px; font-family: var(--head); font-weight: 400; font-size: clamp(34px, 5vw, 50px); line-height: 1.05; }
.banner h1 b { font-weight: 400; color: var(--cyan); }
.banner .tag1 { margin: 0 0 12px; font-weight: 700; font-size: 20px; color: #fff; }
.banner .hello { color: var(--muted); margin: 0; }
.banner .hello b { color: var(--cyan); }
.banner .info { color: var(--cyan); font-weight: 700; font-size: 15px; margin: 4px 0 14px; }
.pill { display: inline-block; border: 1.5px solid var(--edge); background: rgba(255,255,255,.08); color: #fff; border-radius: 999px; padding: 9px 22px; font-weight: 700; font-size: 17px; text-decoration: none; transition: background .2s, border-color .2s, transform .2s; }
.pill:hover { background: rgba(56,189,248,.22); border-color: var(--cyan); transform: translateY(-2px); }
.pill.solid { background: linear-gradient(90deg, #2563eb, #8b5cf6); border: 0; }
.tiles { display: grid; gap: 14px; grid-template-columns: repeat(auto-fit, minmax(128px, 1fr)); }
.tile { display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 4px; min-height: 118px; padding: 12px 8px; text-align: center; text-decoration: none; color: var(--text); border: 1.2px solid var(--edge); border-radius: 22px; background: rgba(255,255,255,.07); transition: transform .2s, border-color .2s, background .2s, box-shadow .2s; }
.tile svg { color: var(--cyan); margin-bottom: 4px; }
.tile b { font-size: 17px; color: #fff; }
.tile small { color: var(--muted); font-size: 13px; font-weight: 500; }
.tile:hover { transform: translateY(-3px); border-color: var(--cyan); background: rgba(56,189,248,.12); box-shadow: 0 0 24px rgba(56,189,248,.3); }
.duo { display: grid; gap: 16px; grid-template-columns: minmax(0, 2.2fr) minmax(250px, 1fr); }
.who { display: flex; align-items: center; gap: 14px; margin-bottom: 14px; }
.who .big { width: 64px; height: 64px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-family: var(--head); font-size: 28px; color: #fff; background: linear-gradient(135deg, #38bdf8, #8b5cf6); flex: none; }
.who b { display: block; font-size: 20px; color: #fff; overflow-wrap: anywhere; }
.who span { color: var(--muted); font-size: 15px; }
.line { display: flex; justify-content: space-between; gap: 10px; padding: 3px 0; color: var(--muted); }
.line b { color: #fff; }
.stats4 { display: grid; gap: 16px; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); }
.stat4 strong { display: block; font-family: var(--head); font-weight: 400; font-size: 38px; color: var(--c); text-shadow: 0 0 16px color-mix(in srgb, var(--c) 55%, transparent); line-height: 1.15; }
.stat4 span { color: var(--muted); }
.stat4 .go2 { display: block; margin-top: 6px; color: var(--cyan); font-weight: 700; text-decoration: none; letter-spacing: .1em; }
.stat4 h3 { margin: 0; color: #fff; font-size: 19px; }
.cols { display: grid; gap: 16px; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); }
.row { display: flex; align-items: center; gap: 12px; padding: 10px 12px; border-radius: 16px; border-left: 3px solid var(--cyan); background: rgba(255,255,255,.06); text-decoration: none; color: var(--text); margin-bottom: 8px; transition: background .2s, transform .2s; }
.row:hover { background: rgba(56,189,248,.14); transform: translateX(3px); }
.row b { display: block; color: #fff; }
.row small { color: var(--muted); font-size: 14px; }
.row .sp { flex: 1; min-width: 0; }
.row .when { color: var(--muted); font-size: 13px; white-space: nowrap; }
.bar2 { margin: 10px 0 14px; }
.bar2 .lab { display: flex; justify-content: space-between; color: var(--muted); font-size: 15px; margin-bottom: 4px; }
.bar2 .lab b { color: #fff; }
.bar2 .track { height: 10px; border-radius: 99px; background: rgba(255,255,255,.1); overflow: hidden; }
.bar2 .fill { height: 100%; border-radius: 99px; background: linear-gradient(90deg, var(--c), #8b5cf6); transition: width .9s cubic-bezier(.2,.7,.2,1); }
.week { display: flex; align-items: flex-end; gap: 10px; height: 150px; padding-top: 8px; }
.week div { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: flex-end; height: 100%; color: var(--muted); font-size: 13px; }
.week i { display: block; width: 100%; max-width: 46px; min-height: 4px; border-radius: 10px 10px 4px 4px; background: linear-gradient(180deg, #38bdf8, #2563eb); margin-bottom: 6px; }
.head1 { margin: 0 0 2px; font-family: var(--head); font-weight: 400; font-size: clamp(26px, 4vw, 36px); }
.head1 + p { margin: 0 0 18px; color: var(--muted); }
.empty { color: var(--muted); }
.btn2 { border: 1.5px solid var(--edge); background: rgba(255,255,255,.08); color: var(--text); border-radius: 999px; padding: 9px 20px; font-weight: 700; font-size: 16px; }
.btn2:hover { border-color: var(--cyan); }
.btn2.on { background: linear-gradient(90deg, #3b6cf6, #8b5cf6); border-color: transparent; color: #fff; }
.btn2.danger { border-color: #fb7185; color: #fb7185; }
.opts { display: flex; flex-wrap: wrap; gap: 10px; margin-top: 12px; }
.glass p.note { margin: 0; color: var(--muted); }

/* browse: list on the left, reader on the right */
.split { display: grid; gap: 16px; grid-template-columns: minmax(280px, 360px) minmax(0, 1fr); align-items: start; }
.chips { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 14px; }
.chip { border: 1.2px solid var(--edge); background: rgba(255,255,255,.07); color: var(--text); border-radius: 999px; padding: 4px 14px; font-weight: 700; font-size: 15px; text-decoration: none; }
.chip.on { background: linear-gradient(90deg, #3b6cf6, #8b5cf6); border-color: transparent; color: #fff; }
.alist { padding: 10px; max-height: calc(100vh - 230px); overflow-y: auto; }
.alist a { display: block; padding: 11px 14px; border-radius: 16px; color: #fff; font-weight: 700; text-decoration: none; margin-bottom: 4px; transition: background .2s; }
.alist a small { display: block; color: var(--muted); font-weight: 500; font-size: 13px; }
.alist a:hover { background: rgba(255,255,255,.1); }
.alist a.sel { background: linear-gradient(90deg, #5b6df6, #8b5cf6); }
.alist a.sel small { color: #e9e4ff; }
.reader { padding: 24px 28px; min-height: 360px; }
.reader.sz1 { font-size: 20px; } .reader.sz2 { font-size: 22px; }
.reader h1 { margin: 0 0 6px; font-family: var(--head); font-weight: 400; font-size: clamp(26px, 3.4vw, 38px); line-height: 1.15; color: var(--cyan); text-shadow: 0 0 16px rgba(56,189,248,.4); }
.reader .meta { display: flex; flex-wrap: wrap; align-items: center; gap: 12px; margin-bottom: 8px; }
.reader .desc { color: var(--muted); font-size: 1.05em; }
.reader h2 { margin: 28px 0 8px; font-family: var(--head); font-weight: 400; font-size: 20px; color: var(--lav); }
.reader h2 span { color: var(--cyan); }
.reader h3 { margin: 18px 0 6px; color: #7dd3fc; }
.reader p { margin: 8px 0; } .reader li { margin: 4px 0; } .reader b { color: #fff; }
.reader pre { margin: 12px 0; padding: 14px; border-radius: 14px; overflow-x: auto; background: #020b04; border: 1px solid rgba(56,189,248,.35); color: #38bdf8; font: 14px/1.5 ui-monospace, Menlo, Consolas, monospace; }
.reader ul.refs { color: var(--muted); font-size: .9em; word-break: break-word; }
.tag { display: inline-block; padding: 2px 12px; border-radius: 999px; font-size: 13px; font-weight: 700; letter-spacing: .06em; color: var(--cyan); border: 1px solid var(--line); }
.star { margin-left: auto; display: inline-flex; align-items: center; gap: 8px; }
.star.on svg { fill: #fbbf24; color: #fbbf24; }
.back { display: none; margin-bottom: 12px; padding: 8px 16px; border-radius: 999px; background: none; color: var(--cyan); border: 1.5px solid var(--line); font-family: var(--head); font-size: 11px; letter-spacing: .1em; }
.empty-reader { display: flex; align-items: center; min-height: 260px; color: var(--muted); font-size: 20px; }
.scrim { position: fixed; inset: 0; z-index: 44; background: rgba(2,5,16,.6); }

@media (max-width: 1100px) { .duo { grid-template-columns: 1fr; } .banner { flex-direction: column; align-items: flex-start; } }
@media (max-width: 900px) {
  .menu-btn { display: flex; }
  .top { padding: calc(10px + env(safe-area-inset-top)) 14px 10px; gap: 10px; flex-wrap: wrap; }
  .brand b { font-size: 18px; }
  .brand img { width: 32px; height: 32px; }
  .top .avatar { margin-left: 0; }
  .menu-btn { order: 1; margin-left: auto; }
  .searchwrap { order: 5; flex: 1 1 100%; max-width: none; }
  .shell { padding: 4px 14px 24px; }
  .side { position: fixed; z-index: 45; left: 12px; top: 12px; bottom: 12px; height: auto; min-height: 0; width: min(300px, 86vw); transform: translateX(-120%); transition: transform .32s cubic-bezier(.2,.7,.2,1); }
  .side { background: #0a1230; }
  .side.open { transform: none; }
  .split { grid-template-columns: 1fr; }
  .split.reading .listcol { display: none; }
  .split:not(.reading) .readcol { display: none; }
  .back { display: inline-flex; }
  .alist { max-height: none; }
  .reader { padding: 18px 16px; }
  .banner { padding: 18px; }
  .banner .mark { width: 96px; height: 96px; }
}

/* quiz */
.qbox { max-width: 1100px; }
.qq { font-family: var(--head); font-weight: 400; font-size: clamp(20px, 2.6vw, 28px); line-height: 1.3; margin: 4px 0 20px; }
.qgrid { display: grid; gap: 12px; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); }
.qopt { border: 1.5px solid var(--edge); background: rgba(255,255,255,.07); color: #fff; border-radius: 24px; padding: 18px 16px; min-height: 78px; font-weight: 700; font-size: 18px; text-align: center; transition: border-color .2s, background .2s, transform .2s; }
.qopt:hover:not(:disabled) { border-color: var(--cyan); background: rgba(56,189,248,.14); transform: translateY(-2px); }
.qopt:disabled { cursor: default; color: #fff; }
.qopt.ok { background: rgba(45,212,191,.26); border-color: #2dd4bf; }
.qopt.bad { background: rgba(244,114,182,.24); border-color: #f472b6; }
.fb { min-height: 28px; margin-top: 18px; font-weight: 700; font-size: 19px; }
.why { color: var(--muted); min-height: 26px; }
.big-score { font-family: var(--head); font-size: clamp(34px, 6vw, 52px); color: var(--cyan); }

/* ---------- login (same lamp scene as the desktop app) ---------- */
body.locked { overflow: hidden; }
.login { --acc: #38bdf8; position: fixed; inset: 0; z-index: 100; background: #060914; transition: opacity .5s; overflow: hidden; }
.login.gone { opacity: 0; pointer-events: none; }
#scene { position: absolute; inset: 0; width: 100%; height: 100%; display: block; touch-action: manipulation; }
.bulb-btn {
  position: absolute; z-index: 3; top: calc(12px + env(safe-area-inset-top)); right: 12px; width: 48px; height: 48px; border-radius: 50%;
  display: flex; align-items: center; justify-content: center; padding: 0; color: var(--acc);
  background: rgba(8, 14, 32, .75); border: 1.5px solid color-mix(in srgb, var(--acc) 65%, transparent);
  box-shadow: 0 0 16px color-mix(in srgb, var(--acc) 30%, transparent);
}
.login.lit .bulb-btn { background: color-mix(in srgb, var(--acc) 25%, #08101f); box-shadow: 0 0 22px color-mix(in srgb, var(--acc) 55%, transparent); }
@media (min-aspect-ratio: 1/1) { .bulb-btn { width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); opacity: 0; } .bulb-btn:focus-visible { width: 48px; height: 48px; clip: auto; opacity: 1; } }
.holder {
  position: absolute; top: 0; bottom: 0; left: 50%; right: 0; display: flex; padding: 26px; overflow-y: auto;
  opacity: 0; visibility: hidden; pointer-events: none; transition: opacity .4s, visibility 0s .4s;
}
.login.lit .holder { opacity: 1; visibility: visible; pointer-events: auto; transition: opacity .6s .25s, visibility 0s; }
.lcard {
  width: min(100%, 500px); margin: auto; padding: 34px 40px 28px; border-radius: 30px;
  background: rgba(8, 14, 32, .86); border: 1.8px solid var(--acc);
  box-shadow: 0 0 22px color-mix(in srgb, var(--acc) 34%, transparent), 0 0 70px color-mix(in srgb, var(--acc) 16%, transparent);
}
.lcard .logo2 { font-family: var(--head); font-weight: 700; font-size: 34px; line-height: 1.1; color: var(--acc); text-shadow: 0 0 18px color-mix(in srgb, var(--acc) 60%, transparent); }
.lcard .ltag { margin: 4px 0 20px; font-weight: 700; font-size: 12px; letter-spacing: .06em; color: var(--muted); }
.lcard h2 { margin: 0; font-family: var(--head); font-weight: 700; font-size: 22px; color: #fff; }
.lcard .sub { margin: 4px 0 18px; color: var(--muted); font-size: 15px; font-weight: 500; }
.lcard label { display: block; margin: 0 0 6px; font-weight: 700; font-size: 12px; letter-spacing: .14em; color: var(--acc); }
.lcard input {
  display: block; width: 100%; margin: 0 0 14px; padding: 12px 16px; border-radius: 16px; font: inherit; font-size: 17px; color: var(--text);
  background: rgba(6, 11, 26, .92); border: 1.4px solid color-mix(in srgb, var(--acc) 38%, transparent); outline: 0; transition: border-color .2s, box-shadow .2s;
}
.lcard input:focus { border-color: var(--acc); box-shadow: 0 0 0 3px color-mix(in srgb, var(--acc) 22%, transparent), 0 0 18px color-mix(in srgb, var(--acc) 35%, transparent); }
.msg { min-height: 22px; margin: 0 0 10px; font-weight: 700; font-size: 14px; }
.msg.err { color: #fb7185; } .msg.ok { color: #34d399; }
.go.wide { width: 100%; padding: 14px 0; font-size: 13px; }
.go:disabled { opacity: .6; }
.toggle { display: block; margin: 12px auto 0; background: none; border: 0; color: var(--acc); font-weight: 700; font-size: 15px; }
.fine { margin: 12px 0 0; color: #7f8ea8; font-size: 13px; text-align: center; }
@media (max-aspect-ratio: 1/1) {
  .holder { left: 0; top: auto; max-height: 100%; padding: 12px; }
  .lcard { padding: 22px 20px 18px; border-radius: 26px; }
  .lcard .logo2 { font-size: 26px; }
  .lcard .ltag { margin-bottom: 12px; font-size: 11px; }
  .lcard .sub { margin-bottom: 12px; }
  .lcard input { margin-bottom: 10px; padding: 10px 14px; }
}
@media (max-aspect-ratio: 1/1) and (max-height: 760px) {
  .holder { padding: 8px; }
  .lcard { padding: 16px 16px 12px; }
  .lcard .sub, .lcard .fine { display: none; }
  .lcard .ltag { margin-bottom: 8px; }
  .lcard input { margin-bottom: 8px; padding: 8px 12px; }
  .lcard label { margin-bottom: 4px; }
  .msg { min-height: 18px; margin-bottom: 6px; }
  .go.wide { padding: 11px 0; }
  .toggle { margin-top: 6px; }
}

.pwrow { position: relative; margin-bottom: 14px; }
.lcard .pwrow input { margin-bottom: 0; padding-right: 54px; }
.eye { position: absolute; top: 50%; right: 8px; transform: translateY(-50%); width: 38px; height: 38px; padding: 0; display: flex; align-items: center; justify-content: center; background: none; border: 0; border-radius: 50%; color: var(--acc); }
.eye:focus-visible { outline: 2px solid var(--acc); }
.eye .off { display: none; }
.eye.on .off { display: block; }
.eye.on .see { display: none; }
@media (max-aspect-ratio: 1/1) { .pwrow { margin-bottom: 10px; } }
@media (max-aspect-ratio: 1/1) and (max-height: 760px) { .pwrow { margin-bottom: 8px; } .eye { width: 32px; height: 32px; } }
</style>
</head>
<body>
<noscript><h1>Search IT</h1><p>Search IT is a Java-based IT learning platform with 37 articles in 7 categories (programming, networking, cybersecurity, databases, web development and more), a study plan, progress tracking and a 140-question quiz. Free for desktop, Android and the web.</p><p>This web version needs JavaScript. You can also <a href="download.html">download the desktop or Android app</a>.</p></noscript>
<div class="app" id="app">
  <header class="top">
    <a class="brand" href="#/"><img src="icon.svg" alt=""><b>SEARCH<i>IT</i></b></a>
    <div class="searchwrap">
      <form class="search" id="form" autocomplete="off">
        <input id="q" type="search" placeholder="Search topics: Java, DNS, blockchain..." aria-label="Search articles" enterkeyhint="search">
        <button class="go" type="submit">SEARCH</button>
      </form>
      <div class="sugg" id="sugg"></div>
    </div>
    <button class="avatar" id="avatar" type="button" aria-label="Your profile">?</button>
    <button class="menu-btn" id="menuBtn" type="button" aria-label="Open the menu"><svg viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M4 7h16M4 12h16M4 17h16"/></svg></button>
  </header>
  <div class="shell">
    <aside class="side" id="side">
      <nav class="nav" id="nav" aria-label="Main menu"></nav>
      <div class="grow"></div>
      <div class="quote">&ldquo;Knowledge is the key<br>to a smarter future.&rdquo;</div>
      <div class="ver">SEARCH IT v1.0.0</div>
    </aside>
    <main id="view"><p class="empty">Loading articles...</p></main>
  </div>
</div>
<div class="scrim" id="scrim" hidden></div>

<div class="login" id="login" role="dialog" aria-label="Log in to Search IT">
  <canvas id="scene"></canvas>
  <button class="bulb-btn" id="lampBtn" type="button" aria-label="Turn the lamp light on or off" title="Light on / off"><svg viewBox="0 0 24 24" width="26" height="26" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 18h6M10 21h4M12 3a6 6 0 0 0-3.6 10.8c.6.5 1.1 1.3 1.1 2.2h5c0-.9.5-1.7 1.1-2.2A6 6 0 0 0 12 3z"/></svg></button>
  <div class="holder">
    <form class="lcard" id="authForm" novalidate>
      <div class="logo2">SEARCH IT</div>
      <div class="ltag">IT LEARNING AND RESOURCE DISCOVERY PLATFORM</div>
      <h2 id="auTitle">Welcome back</h2>
      <p class="sub" id="auSub">The light's on. Log in to continue.</p>
      <label for="auUser" id="auUserL">USERNAME OR EMAIL</label>
      <input id="auUser" autocomplete="username" autocapitalize="none" spellcheck="false" maxlength="60">
      <div id="auEmailRow" hidden>
        <label for="auEmail">EMAIL</label>
        <input id="auEmail" type="email" autocomplete="email" autocapitalize="none" spellcheck="false" maxlength="80">
      </div>
      <label for="auPass">PASSWORD</label>
            <div class="pwrow">
        <input id="auPass" type="password" autocomplete="current-password" maxlength="64">
        <button class="eye" id="auEye" type="button" aria-label="Show password" aria-pressed="false"><svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><g class="see"><path d="M1 12s4-7 11-7 11 7 11 7-4 7-11 7S1 12 1 12z"/><circle cx="12" cy="12" r="3"/></g><g class="off"><path d="M17.9 17.9A10.9 10.9 0 0 1 12 19C5 19 1 12 1 12a18.5 18.5 0 0 1 5.1-5.9M9.9 5.1A10.4 10.4 0 0 1 12 5c7 0 11 7 11 7a18.6 18.6 0 0 1-2.2 3.2M14.1 14.1a3 3 0 1 1-4.2-4.2"/><path d="M1 1l22 22"/></g></svg></button>
      </div>
      <p class="msg" id="auMsg" role="status"></p>
      <button class="go wide" id="auGo" type="submit">LOG IN</button>
      <button class="toggle" id="auToggle" type="button">New here? Create an account</button>
      <p class="fine">Accounts are saved only in this browser, on this device.</p>
    </form>
  </div>
</div>

<script>
const CATS = ["Programming", "Computer Fundamentals", "Networking", "Web Development", "Database Management", "Cybersecurity", "Emerging Technologies"];
const GLOW = ["#38bdf8", "#8b5cf6", "#22d3ee", "#a78bfa", "#60a5fa", "#c084fc", "#2dd4bf"];
let ARTICLES = [];
let QUIZ = [];
let currentUser = null;

const $ = (s) => document.querySelector(s);
const esc = (s) => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
const view = $("#view");

/* ---------- icons ---------- */
const ICONS = {
  home: '<path d="M3 11l9-8 9 8"/><path d="M5 10v10h5v-6h4v6h5V10"/>',
  browse: '<rect x="3" y="3" width="7.5" height="7.5" rx="2"/><rect x="13.5" y="3" width="7.5" height="7.5" rx="2"/><rect x="3" y="13.5" width="7.5" height="7.5" rx="2"/><rect x="13.5" y="13.5" width="7.5" height="7.5" rx="2"/>',
  chart: '<path d="M5 20v-7M12 20V5M19 20v-10"/>',
  plan: '<rect x="3" y="5" width="18" height="16" rx="3"/><path d="M8 3v4M16 3v4M3 10h18M9 15l2 2 4-4"/>',
  quiz: '<circle cx="12" cy="12" r="9"/><path d="M9.5 9.5a2.6 2.6 0 0 1 5 .8c0 1.7-2.5 2-2.5 3.7M12 17.2v.01"/>',
  star: '<path d="M12 3l2.8 5.7 6.2.9-4.5 4.4 1 6.2L12 17.3 6.5 20.2l1-6.2L3 9.6l6.2-.9z"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 4-6 8-6s8 2 8 6"/>',
  info: '<circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.01"/>',
  gear: '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M4.9 4.9l2.1 2.1M17 17l2.1 2.1M4.9 19.1L7 17M17 7l2.1-2.1"/>',
  logout: '<path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9"/>',
  search: '<circle cx="10.5" cy="10.5" r="7"/><path d="M21 21l-5.2-5.2"/>',
  code: '<path d="M8 7l-5 5 5 5M16 7l5 5-5 5M14 4l-4 16"/>',
  globe: '<circle cx="12" cy="12" r="9"/><ellipse cx="12" cy="12" rx="4" ry="9"/><path d="M3 12h18"/>',
  shield: '<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/>',
  db: '<ellipse cx="12" cy="5" rx="8" ry="3"/><path d="M4 5v14c0 1.7 3.6 3 8 3s8-1.3 8-3V5M4 12c0 1.7 3.6 3 8 3s8-1.3 8-3"/>',
  monitor: '<rect x="2" y="4" width="20" height="13" rx="2"/><path d="M8 21h8M12 17v4"/>',
  chip: '<rect x="7" y="7" width="10" height="10" rx="2"/><path d="M9.5 3v4M14.5 3v4M9.5 17v4M14.5 17v4M3 9.5h4M3 14.5h4M17 9.5h4M17 14.5h4"/>'
};
function ic(name, size) {
  const s = size || 22;
  return `<svg viewBox="0 0 24 24" width="${s}" height="${s}" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${ICONS[name] || ""}</svg>`;
}

/* ---------- per-user data, kept in this browser only ---------- */
const dayStr = (off) => { const d = new Date(); d.setDate(d.getDate() - (off || 0)); return d.toLocaleDateString("en-CA"); };
let P = null, PUser = null;
function data() {
  if (P && PUser === currentUser) return P;
  PUser = currentUser;
  try { P = JSON.parse(localStorage.getItem("searchit.data." + (currentUser || "guest").toLowerCase())); } catch (e) { P = null; }
  P = P || {};
  P.read = P.read || {}; P.opens = P.opens || {}; P.saved = P.saved || []; P.hist = P.hist || [];
  P.size = P.size || 0; P.reduce = !!P.reduce; P.goal = P.goal || 3;
  return P;
}
function save() { try { localStorage.setItem("searchit.data." + (currentUser || "guest").toLowerCase(), JSON.stringify(P)); } catch (e) { /* storage blocked */ } }
function recordOpen(a) {
  const d = data(), t = dayStr(0);
  if (!d.read[a.title]) d.read[a.title] = t;
  d.opens[t] = (d.opens[t] || 0) + 1;
  d.hist = d.hist.filter((h) => h.t !== a.title);
  d.hist.unshift({ t: a.title, at: Date.now() });
  d.hist = d.hist.slice(0, 30);
  save();
}
const readCount = () => ARTICLES.filter((a) => data().read[a.title]).length;
const readInCat = (c) => ARTICLES.filter((a) => a.category === c && data().read[a.title]).length;
const catTotal = (c) => ARTICLES.filter((a) => a.category === c).length;
function startedCats() { return categoryNames().filter((c) => readInCat(c) > 0).length; }
function streak() {
  const d = data();
  let off = d.opens[dayStr(0)] ? 0 : 1, n = 0;
  while (d.opens[dayStr(off)]) { n++; off++; }
  return n;
}
function weekCounts() {
  const out = [];
  for (let i = 6; i >= 0; i--) {
    const day = dayStr(i), d = new Date(); d.setDate(d.getDate() - i);
    out.push([d.toLocaleDateString("en-US", { weekday: "short" }), ARTICLES.filter((a) => data().read[a.title] === day).length]);
  }
  return out;
}
const isSaved = (title) => data().saved.includes(title);
function toggleSaved(title) {
  const d = data();
  d.saved = d.saved.includes(title) ? d.saved.filter((t) => t !== title) : d.saved.concat(title);
  save();
  return d.saved.includes(title);
}
const idxOf = (title) => ARTICLES.findIndex((a) => a.title === title);
function nextUnread() {
  const d = data(), last = d.hist.length ? (ARTICLES[idxOf(d.hist[0].t)] || {}).category : null;
  let i = ARTICLES.findIndex((a) => !d.read[a.title] && a.category === last);
  if (i < 0) i = ARTICLES.findIndex((a) => !d.read[a.title]);
  return i;
}
function topCategory() {
  let best = "", n = 0;
  categoryNames().forEach((c) => { const k = readInCat(c); if (k > n) { n = k; best = c; } });
  return best || "None yet";
}
function whenText(ms) {
  const d = new Date(ms), now = new Date();
  const same = d.toDateString() === now.toDateString();
  const time = d.toLocaleTimeString("en-US", { hour: "numeric", minute: "2-digit" });
  return same ? "Today, " + time : d.toLocaleDateString("en-US", { month: "short", day: "numeric" }) + ", " + time;
}

/* ---------- article text: same mini-markdown as the desktop app ---------- */
function fmt(s) { return esc(s).replace(/\*\*(.+?)\*\*/g, "<b>$1</b>"); }
function renderText(text) {
  let html = "", list = null;
  const close = () => { if (list) { html += "</" + list + ">"; list = null; } };
  text.split("\n").forEach((raw) => {
    const line = raw.trim();
    if (!line) return;
    if (line.startsWith("### ")) { close(); html += "<h3>" + fmt(line.slice(4)) + "</h3>"; }
    else if (line.startsWith("- ")) { if (list !== "ul") { close(); html += "<ul>"; list = "ul"; } html += "<li>" + fmt(line.slice(2)) + "</li>"; }
    else if (/^\d+\.\s/.test(line)) { if (list !== "ol") { close(); html += "<ol>"; list = "ol"; } html += "<li>" + fmt(line.replace(/^\d+\.\s/, "")) + "</li>"; }
    else { close(); html += "<p>" + fmt(line) + "</p>"; }
  });
  close();
  return html;
}
function renderContent(text) {
  return String(text || "").split("```").map((part, i) => {
    if (i % 2 === 1) {
      let code = part;
      const nl = code.indexOf("\n");
      if (nl !== -1 && /^[a-zA-Z]+$/.test(code.slice(0, nl).trim())) code = code.slice(nl + 1);
      return "<pre>" + esc(code.replace(/^\n|\n$/g, "")) + "</pre>";
    }
    return renderText(part);
  }).join("");
}

/* ---------- search ---------- */
function search(q) {
  const words = q.toLowerCase().split(/\s+/).filter(Boolean);
  if (!words.length) return ARTICLES.map((a, i) => i);
  const scored = [];
  ARTICLES.forEach((a, i) => {
    const title = a.title.toLowerCase(), cat = a.category.toLowerCase(), desc = a.description.toLowerCase();
    const body = a.sections.map((s) => s.title + " " + s.content).join(" ").toLowerCase();
    let score = 0, ok = true;
    words.forEach((w) => {
      let s = 0;
      if (title.includes(w)) s += 10;
      if (cat.includes(w)) s += 6;
      if (desc.includes(w)) s += 4;
      if (body.includes(w)) s += 1;
      if (!s) ok = false;
      score += s;
    });
    if (ok) scored.push([score, i]);
  });
  return scored.sort((x, y) => y[0] - x[0]).map((p) => p[1]);
}
function categoryNames() {
  const present = [...new Set(ARTICLES.map((a) => a.category))];
  return CATS.filter((c) => present.includes(c)).concat(present.filter((c) => !CATS.includes(c)));
}

/* ---------- small building blocks ---------- */
let rn = 0;
const rise = () => `class="rise" style="--i:${rn++}"`;
function show(html) { rn = 0; view.innerHTML = `<div class="page">${html}</div>`; window.scrollTo(0, 0); }
function head(title, sub) { return `<h1 class="head1">${esc(title)}</h1><p>${esc(sub)}</p>`; }
function rowLink(i, extra) {
  const a = ARTICLES[i];
  return `<a class="row" href="#/article/${i}"><div class="sp"><b>${esc(a.title)}</b><small>${esc(a.category)}</small></div>${extra ? `<span class="when">${esc(extra)}</span>` : ""}</a>`;
}
function bars() {
  return categoryNames().map((c, k) => {
    const r = readInCat(c), t = catTotal(c), pct = t ? Math.round(100 * r / t) : 0;
    return `<div class="bar2" style="--c:${GLOW[k % GLOW.length]}"><div class="lab"><span>${esc(c)}</span><b>${r} of ${t}</b></div><div class="track"><div class="fill" data-w="${pct}" style="width:0"></div></div></div>`;
  }).join("");
}
function growBars() { requestAnimationFrame(() => requestAnimationFrame(() => view.querySelectorAll(".fill").forEach((f) => { f.style.width = f.dataset.w + "%"; }))); }
function countUp(el, target) {
  const start = performance.now();
  const step = (t) => { const p = Math.min(1, (t - start) / 900), e = 1 - Math.pow(1 - p, 3); el.textContent = Math.round(target * e); if (p < 1) requestAnimationFrame(step); };
  requestAnimationFrame(step);
}

/* ---------- screens ---------- */
const TOPICS = [
  ["Programming", "Programming", "code"], ["Networking", "Networking", "globe"], ["Cybersecurity", "Cybersecurity", "shield"],
  ["Databases", "Database Management", "db"], ["Web Dev", "Web Development", "monitor"], ["Emerging Tech", "Emerging Technologies", "chip"]
];
const MARK = '<svg class="mark" viewBox="0 0 128 128" fill="none" stroke="url(#mg)" stroke-width="7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><defs><linearGradient id="mg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#38bdf8"/><stop offset="1" stop-color="#8b5cf6"/></linearGradient></defs><path d="M10 30c18-6 36-4 50 6v62c-14-10-32-12-50-6z"/><path d="M60 36c14-10 28-12 40-8v26"/><circle cx="84" cy="74" r="20"/><path d="M99 89l18 18"/></svg>';

function overviewView() {
  const d = data(), cats = categoryNames();
  const refs = ARTICLES.reduce((n, a) => n + a.references.length, 0);
  const now = new Date();
  const dateText = now.toLocaleDateString("en-US", { weekday: "long" }) + " " + now.getDate() + " " + now.toLocaleDateString("en-US", { month: "long" });
  const total = ARTICLES.length, read = readCount(), st = streak();
  const cont = nextUnread();
  const recent = d.hist.slice(0, 3).map((h) => idxOf(h.t)).filter((i) => i >= 0);
  const sugg = ARTICLES.map((a, i) => i).filter((i) => !d.read[ARTICLES[i].title] && i !== cont).slice(0, 2);

  let h = `<div class="stack">`;
  h += `<section ${rise()}><div class="glass banner">${MARK}<div class="txt"><p class="kick">IT LEARNING PLATFORM</p><h1>SEARCH <b>IT</b></h1><p class="tag1">Dive into the world of Information Technology.</p><p class="hello">Welcome back, <b>${esc(currentUser)}</b></p><p class="hello">Search. Discover. Learn. Pick a topic below, or type in the search bar above.</p><p class="info">${esc(dateText)} &middot; ${total} articles &middot; ${cats.length} categories &middot; ${refs} references</p><a class="pill" href="#/browse">Start Searching &rsaquo;</a></div></div></section>`;
  h += `<section ${rise()}><div class="glass"><p class="kick" style="--c:#8b5cf6">POPULAR IT TOPICS</p><div class="tiles">` + TOPICS.map((t) => {
    const n = catTotal(t[1]);
    return `<a class="tile" href="#/browse/${encodeURIComponent(t[1])}">${ic(t[2], 34)}<b>${t[0]}</b><small>${n} ${n === 1 ? "article" : "articles"}</small></a>`;
  }).join("") + `</div></div></section>`;
  h += `<section class="duo" ${rise()}><div class="glass"><p class="kick" style="--c:#a78bfa">QUICK ACCESS</p><div class="tiles">` +
    [["Search", "search", "Find any topic", "#/browse"], ["Favorites", "star", "Saved articles", "#/saved"], ["Progress", "chart", "Your learning", "#/progress"], ["Take a Quiz", "quiz", "Test yourself", "#/quiz"]]
      .map((t) => `<a class="tile" href="${t[3]}">${ic(t[1], 34)}<b>${t[0]}</b><small>${t[2]}</small></a>`).join("") +
    `</div></div><div class="glass" style="--c:#38bdf8"><p class="kick">YOUR PROFILE</p><div class="who"><div class="big">${esc(currentUser.charAt(0).toUpperCase())}</div><div><b>${esc(currentUser)}</b><span>Search IT learner</span></div></div>` +
    `<div class="line"><span>Saved articles</span><b>${d.saved.length}</b></div><div class="line"><span>Articles opened</span><b>${d.hist.length}</b></div><div class="line"><span>Reading streak</span><b>${st} ${st === 1 ? "day" : "days"}</b></div></div></section>`;
  h += `<section class="stats4" ${rise()}>` +
    `<div class="glass stat4" style="--c:#38bdf8"><p class="kick">ARTICLES READ</p><strong data-n="${read}">0</strong><span>of ${total} &middot; ${total ? Math.round(100 * read / total) : 0}%</span></div>` +
    `<div class="glass stat4" style="--c:#8b5cf6"><p class="kick">CATEGORIES STARTED</p><strong data-n="${startedCats()}">0</strong><span>of ${cats.length}</span></div>` +
    `<div class="glass stat4" style="--c:#2dd4bf"><p class="kick">READING STREAK</p><strong data-n="${st}">0</strong><span>${st === 1 ? "day" : "days"}</span></div>` +
    `<div class="glass stat4" style="--c:#a78bfa"><p class="kick">CONTINUE LEARNING</p>` + (cont >= 0
      ? `<h3>${esc(ARTICLES[cont].title)}</h3><span>${esc(ARTICLES[cont].category)}</span><a class="go2" href="#/article/${cont}">OPEN &rsaquo;</a>`
      : `<span>You have read every article. Great job!</span>`) + `</div></section>`;
  h += `<section class="cols" ${rise()}><div class="glass"><p class="kick">PROGRESS BY CATEGORY</p>${bars()}</div><div class="stack"><div class="glass"><p class="kick" style="--c:#c084fc">RECENTLY VIEWED</p>` +
    (recent.length ? recent.map((i) => rowLink(i)).join("") : `<p class="empty">Nothing here yet. Open an article and it will show up here.</p>`) +
    `</div><div class="glass"><p class="kick" style="--c:#2dd4bf">SUGGESTED TODAY</p>` +
    (sugg.length ? sugg.map((i) => rowLink(i)).join("") : `<p class="empty">You have read every article. Great job!</p>`) + `</div></div></section>`;
  h += `</div>`;
  show(h);
  view.querySelectorAll("strong[data-n]").forEach((el) => countUp(el, +el.dataset.n));
  growBars();
}

const B = { cat: "", q: "" };
function browseView(sel) {
  const cats = categoryNames();
  let ids = search(B.q);
  if (B.cat) ids = ids.filter((i) => ARTICLES[i].category === B.cat);
  const a = sel >= 0 ? ARTICLES[sel] : null;
  if (a) recordOpen(a);

  const chips = [["All", "#/browse", !B.cat]].concat(cats.map((c) => [c, "#/browse/" + encodeURIComponent(c), B.cat === c]))
    .map((c) => `<a class="chip${c[2] ? " on" : ""}" href="${c[1]}">${esc(c[0])}</a>`).join("");
  const note = B.q ? `<p class="empty" style="margin:0 0 10px">${ids.length} result${ids.length === 1 ? "" : "s"} for &ldquo;${esc(B.q)}&rdquo;</p>` : "";
  const list = ids.length
    ? ids.map((i) => `<a href="#/article/${i}" class="${i === sel ? "sel" : ""}">${esc(ARTICLES[i].title)}<small>${esc(ARTICLES[i].category)}</small></a>`).join("")
    : `<p class="empty" style="padding:10px 14px">No matching articles found.</p>`;

  let reader;
  if (a) {
    let n = 1;
    const sections = a.sections.map((s) => `<h2><span>${n++}.</span> ${esc(s.title)}</h2>${renderContent(s.content)}`).join("");
    const refs = a.references.map((r) => "<li>" + esc(r).replace(/(https?:\/\/[^\s)]+)/g, '<a href="$1" target="_blank" rel="noopener">$1</a>') + "</li>").join("");
    reader = `<button class="back" type="button" data-act="back">&larr; BACK TO LIST</button><article class="glass reader sz${data().size}"><div class="meta"><span class="tag">${esc(a.category)}</span><button class="btn2 star${isSaved(a.title) ? " on" : ""}" type="button" data-act="star" data-t="${esc(a.title)}">${ic("star", 18)} <span>${isSaved(a.title) ? "Saved" : "Save"}</span></button></div><h1>${esc(a.title)}</h1><p class="desc">${esc(a.description)}</p>${sections}<h2>References</h2><ul class="refs">${refs}</ul></article>`;
  } else {
    reader = `<div class="glass reader empty-reader">${ARTICLES.length} articles. Select one from the list.</div>`;
  }
  show(`<div class="chips">${chips}</div><div class="split${a ? " reading" : ""}"><div class="listcol">${note}<div class="glass alist">${list}</div></div><div class="readcol">${reader}</div></div>`);
}

function progressView() {
  const total = ARTICLES.length, read = readCount(), st = streak();
  const wk = weekCounts(), max = Math.max(1, ...wk.map((w) => w[1]));
  show(head("Progress", "How far you have come. Opening an article counts it as read.") + `<div class="stack">` +
    `<section class="stats4" ${rise()}><div class="glass stat4" style="--c:#38bdf8"><p class="kick">ARTICLES READ</p><strong data-n="${read}">0</strong><span>of ${total}</span></div>` +
    `<div class="glass stat4" style="--c:#8b5cf6"><p class="kick">CATEGORIES STARTED</p><strong data-n="${startedCats()}">0</strong><span>of ${categoryNames().length}</span></div>` +
    `<div class="glass stat4" style="--c:#2dd4bf"><p class="kick">READING STREAK</p><strong data-n="${st}">0</strong><span>${st === 1 ? "day" : "days"}</span></div>` +
    `<div class="glass stat4" style="--c:#a78bfa"><p class="kick">SAVED ARTICLES</p><strong data-n="${data().saved.length}">0</strong><span>favorites</span></div></section>` +
    `<section class="cols" ${rise()}><div class="glass"><p class="kick">PROGRESS BY CATEGORY</p>${bars()}</div><div class="glass"><p class="kick" style="--c:#8b5cf6">ARTICLES READ THIS WEEK</p><div class="week">` +
    wk.map((w) => `<div><i style="height:${Math.round(100 * w[1] / max)}%"></i>${w[1]}<br>${w[0]}</div>`).join("") + `</div></div></section></div>`);
  view.querySelectorAll("strong[data-n]").forEach((el) => countUp(el, +el.dataset.n));
  growBars();
}

function savedView() {
  const ids = data().saved.map(idxOf).filter((i) => i >= 0);
  show(head("Saved", "Your favorite articles, kept on this device.") +
    (ids.length ? `<div class="glass">${ids.map((i) => rowLink(i)).join("")}</div>` : `<div class="glass"><p class="note">Nothing saved yet. Open an article and tap Save.</p></div>`));
}

function historyView() {
  const items = data().hist.map((h) => [idxOf(h.t), h.at]).filter((p) => p[0] >= 0);
  show(head("History", "The articles you opened most recently.") +
    (items.length ? `<div class="glass">${items.map((p) => rowLink(p[0], whenText(p[1]))).join("")}<div class="opts"><button class="btn2 danger" type="button" data-act="clearHist">Clear history</button></div></div>` : `<div class="glass"><p class="note">Nothing here yet. Open an article and it will show up here.</p></div>`));
}

function profileView() {
  let email = "";
  try { const a = JSON.parse(localStorage.getItem("searchit.accounts")) || {}; email = (a[currentUser.toLowerCase()] || {}).email || ""; } catch (e) { /* ignore */ }
  const d = data(), st = streak(), today = dayStr(0);
  const todayN = Object.values(d.read).filter((v) => v === today).length;
  const cards = [["ARTICLES READ", readCount() + " of " + ARTICLES.length, "#38bdf8"], ["READ TODAY", String(todayN), "#8b5cf6"], ["READING STREAK", st + (st === 1 ? " day" : " days"), "#2dd4bf"],
    ["SAVED ARTICLES", String(d.saved.length), "#a78bfa"], ["ARTICLES OPENED", String(d.hist.length), "#60a5fa"], ["MOST READ TOPIC", topCategory(), "#c084fc"]];
  show(head("Profile", "Your account and learning summary, kept on this device.") + `<div class="stack"><div class="glass who" style="margin:0"><div class="big">${esc(currentUser.charAt(0).toUpperCase())}</div><div><b>${esc(currentUser)}</b><span>Search IT learner${email ? " &middot; " + esc(email) : ""}</span></div></div>` +
    `<section class="stats4">` + cards.map((c) => `<div class="glass stat4" style="--c:${c[2]}"><p class="kick">${c[0]}</p><strong style="font-size:26px">${esc(c[1])}</strong></div>`).join("") + `</section></div>`);
}

function aboutView() {
  const total = ARTICLES.length, n = categoryNames().length;
  const cards = [["SEARCH IT 1.0", `A Java-based IT learning and resource discovery platform with ${total} articles across ${n} categories.`],
    ["WHAT YOU CAN DO", "Search topics, terms and sections, and filter by category.<br>Read full articles, with numbered sections.<br>Save favorites and see your reading history.<br>Follow a study plan and track your progress by category and by week.<br>Take quizzes (" + QUIZ.length + " questions)."],
    ["BUILT WITH", "Java and Swing for the desktop app, Java for the Android app, and plain HTML, CSS and JavaScript for this web version. Accounts (passwords are stored hashed) and progress are saved on your own device only."],
    ["PROJECT", "Final project for Programming 1 (Java), BSIT.<br>Developer: Ralph Jade L. Cabarrubias"],
    ["GET THE APPS", `<a href="download.html">Download the desktop and Android apps</a>`]];
  show(head("About", "What Search IT is and what it can do.") + `<div class="stack">` + cards.map((c) => `<div class="glass" ${rise()}><p class="kick">${c[0]}</p><p class="note" style="color:var(--text)">${c[1]}</p></div>`).join("") + `</div>`);
}

function settingsView() {
  const d = data();
  const opt = (act, val, label, on) => `<button class="btn2${on ? " on" : ""}" type="button" data-act="${act}" data-v="${val}">${label}</button>`;
  show(head("Settings", "Make Search IT move and read the way you like.") + `<div class="stack">` +
    `<div class="glass"><p class="kick">READER TEXT SIZE</p><p class="note">The size of the text when you read an article in Browse.</p><div class="opts">${opt("size", 0, "Small", d.size === 0)}${opt("size", 1, "Medium", d.size === 1)}${opt("size", 2, "Large", d.size === 2)}</div></div>` +
    `<div class="glass"><p class="kick" style="--c:#8b5cf6">MOTION</p><p class="note">Slide and fade effects, and the moving light behind the page.</p><div class="opts">${opt("motion", 0, "Animated", !d.reduce)}${opt("motion", 1, "Reduce motion", d.reduce)}</div></div>` +
    `<div class="glass"><p class="kick" style="--c:#fb7185">RESET</p><p class="note">Clears your reads, streak, saved articles and history on this device.</p><div class="opts"><button class="btn2 danger" type="button" data-act="reset">Reset my progress</button></div></div></div>`);
}


/* ---------- study plan ---------- */
function planView() {
  const d = data(), goal = d.goal || 3, today = dayStr(0);
  const done = ARTICLES.filter((a) => d.read[a.title] === today).length;
  const pool = ARTICLES.map((a, i) => i).filter((i) => !d.read[ARTICLES[i].title]);
  const plan = [], used = [];
  while (plan.length < goal && pool.length) {
    let k = pool.findIndex((i) => !used.includes(ARTICLES[i].category));
    if (k < 0) { used.length = 0; k = 0; }
    used.push(ARTICLES[pool[k]].category);
    plan.push(pool.splice(k, 1)[0]);
  }
  const pct = Math.min(100, Math.round(100 * done / goal));
  const chips = [1, 2, 3, 5].map((n) => `<button class="btn2${n === goal ? " on" : ""}" type="button" data-act="goal" data-v="${n}">${n} ${n === 1 ? "article" : "articles"}</button>`).join("");
  show(head("Study plan", "Pick how much you want to read today and Search IT lines it up for you.") +
    `<div class="stack"><div class="glass" ${rise()}><p class="kick">TODAY'S GOAL</p><h3 style="margin:0 0 8px;font-size:24px">${Math.min(done, goal)} of ${goal} articles done${done >= goal ? " &ndash; goal reached!" : ""}</h3><div class="bar2" style="--c:#6d5cf0;margin:0"><div class="track"><div class="fill" data-w="${pct}" style="width:0"></div></div></div><div class="opts">${chips}</div></div>` +
    `<div class="glass" ${rise()}><p class="kick" style="--c:#2dd4bf">UP NEXT</p>` + (plan.length ? plan.map((i) => rowLink(i)).join("") : `<p class="empty">You have read every article. Amazing work!</p>`) + `</div></div>`);
  growBars();
}

/* ---------- quiz ---------- */
let qz = null;
const shuffle = (arr) => { const a = arr.slice(); for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; };
function startQuiz() {
  const pools = categoryNames().map((c) => shuffle(QUIZ.filter((x) => x.c === c)));
  const out = [];
  for (let k = 0; out.length < 10; k++) {
    let any = false;
    pools.forEach((p) => { if (k < p.length && out.length < 10) { out.push(p[k]); any = true; } });
    if (!any) break;
  }
  qz = { list: shuffle(out), i: 0, score: 0, locked: false, opts: null };
}
function quizView(fresh) {
  if (!QUIZ.length) { show(head("Quiz", "Questions could not be loaded.") + `<div class="glass"><p class="note">Open this page from the website address and try again.</p></div>`); return; }
  if (fresh || !qz) startQuiz();
  const sub = `10 random questions from ${QUIZ.length} in the bank. Pick the correct answer.`;
  if (qz.i >= qz.list.length) {
    const pct = Math.round(100 * qz.score / qz.list.length);
    show(head("Quiz", sub) + `<div class="glass qbox"><p class="kick">RESULT</p><div class="big-score">${qz.score} / ${qz.list.length} (${pct}%)</div><p class="note" style="color:var(--text);margin:8px 0 18px">${pct >= 80 ? "Excellent! You know your IT basics." : pct >= 50 ? "Good job. A little more reading will make it perfect." : "Keep going. Read the articles, then retake the quiz."}</p><button class="btn2 on" type="button" data-act="again">Try again</button></div>`);
    return;
  }
  const q = qz.list[qz.i];
  if (!qz.opts) qz.opts = shuffle(q.a);
  show(head("Quiz", sub) + `<div class="glass qbox" id="qbox"><p class="kick">QUESTION ${qz.i + 1} OF ${qz.list.length} &nbsp;|&nbsp; ${esc(q.c.toUpperCase())}</p><h2 class="qq">${esc(q.q)}</h2><div class="qgrid">` +
    qz.opts.map((o, k) => `<button class="qopt" type="button" data-act="answer" data-k="${k}">${esc(o)}</button>`).join("") + `</div><div class="fb" id="fb"></div><div class="why" id="why"></div></div>`);
}
function answerQuiz(btn) {
  if (!qz || qz.locked) return;
  qz.locked = true;
  const q = qz.list[qz.i], picked = qz.opts[+btn.dataset.k], ok = picked === q.a[0];
  if (ok) qz.score++;
  view.querySelectorAll(".qopt").forEach((b) => { b.disabled = true; if (qz.opts[+b.dataset.k] === q.a[0]) b.classList.add("ok"); });
  if (!ok) btn.classList.add("bad");
  const fb = $("#fb");
  fb.textContent = ok ? "Correct!" : "Not quite. The answer is: " + q.a[0];
  fb.style.color = ok ? "#2dd4bf" : "#f472b6";
  $("#why").textContent = q.why;
  const mine = qz;
  setTimeout(() => {
    if (qz !== mine || !$("#qbox")) return;
    qz.i++; qz.locked = false; qz.opts = null;
    quizView(false);
  }, 2600);
}

/* ---------- routing ---------- */
const NAV = [["Overview", "home", "#/"], ["Browse", "browse", "#/browse"], ["Progress", "chart", "#/progress"], ["Saved", "star", "#/saved"], ["Study plan", "plan", "#/plan"], ["Quiz", "quiz", "#/quiz"], ["History", "clock", "#/history"], ["Profile", "user", "#/profile"], ["About", "info", "#/about"], ["Settings", "gear", "#/settings"]];
function buildNav(active) {
  $("#nav").innerHTML = NAV.map((n) => `<button type="button" data-href="${n[2]}" class="${n[2] === active ? "on" : ""}">${ic(n[1], 22)}<span>${n[0]}</span></button>`).join("") +
    `<hr><button type="button" data-act="logout">${ic("logout", 22)}<span>Log out</span></button>`;
}
function route() {
  if (!ARTICLES.length || !currentUser) return;
  const h = location.hash || "#/";
  closeSugg(); closeDrawer();
  let m, active = "#/";
  if ((m = h.match(/^#\/article\/(\d+)/))) { active = "#/browse"; if (ARTICLES[+m[1]]) browseView(+m[1]); else location.hash = "#/browse"; }
  else if ((m = h.match(/^#\/search\/(.*)/))) { active = "#/browse"; B.cat = ""; B.q = decodeURIComponent(m[1]); $("#q").value = B.q; browseView(-1); }
  else if ((m = h.match(/^#\/browse\/(.+)/))) { active = "#/browse"; B.q = ""; B.cat = decodeURIComponent(m[1]); browseView(-1); }
  else if (h === "#/browse") { active = "#/browse"; B.q = ""; B.cat = ""; browseView(-1); }
  else if (h === "#/progress") { active = h; progressView(); }
  else if (h === "#/saved") { active = h; savedView(); }
  else if (h === "#/plan") { active = h; planView(); }
  else if (h === "#/quiz") { active = h; quizView(true); }
  else if (h === "#/history") { active = h; historyView(); }
  else if (h === "#/profile") { active = h; profileView(); }
  else if (h === "#/about") { active = h; aboutView(); }
  else if (h === "#/settings") { active = h; settingsView(); }
  else overviewView();
  buildNav(active);
}
function applyPrefs() { document.body.classList.toggle("reduce", !!data().reduce); }
function paintUser() {
  $("#avatar").textContent = currentUser ? currentUser.charAt(0).toUpperCase() : "?";
  applyPrefs();
  buildNav(location.hash || "#/");
}
const closeDrawer = () => { $("#side").classList.remove("open"); $("#scrim").hidden = true; };
$("#menuBtn").addEventListener("click", () => { const o = $("#side").classList.toggle("open"); $("#scrim").hidden = !o; });
$("#scrim").addEventListener("click", closeDrawer);
$("#avatar").addEventListener("click", () => { location.hash = "#/profile"; });
const doLogout = () => { location.hash = "#/"; showLogin(); };

$("#nav").addEventListener("click", (e) => {
  const b = e.target.closest("button");
  if (!b) return;
  if (b.dataset.act === "logout") { doLogout(); return; }
  if (b.dataset.href) { if (location.hash === b.dataset.href || (!location.hash && b.dataset.href === "#/")) route(); else location.hash = b.dataset.href; }
});
view.addEventListener("click", (e) => {
  const b = e.target.closest("[data-act]");
  if (!b) return;
  const act = b.dataset.act, d = data();
  if (act === "back") { location.hash = B.q ? "#/search/" + encodeURIComponent(B.q) : B.cat ? "#/browse/" + encodeURIComponent(B.cat) : "#/browse"; }
  else if (act === "star") { const on = toggleSaved(b.dataset.t); b.classList.toggle("on", on); b.querySelector("span").textContent = on ? "Saved" : "Save"; }
  else if (act === "goal") { d.goal = +b.dataset.v; save(); route(); }
  else if (act === "answer") { answerQuiz(b); }
  else if (act === "again") { quizView(true); }
  else if (act === "clearHist") { d.hist = []; save(); route(); }
  else if (act === "size") { d.size = +b.dataset.v; save(); route(); }
  else if (act === "motion") { d.reduce = b.dataset.v === "1"; save(); applyPrefs(); route(); }
  else if (act === "reset") { if (confirm("Reset all of your progress on this device?")) { d.read = {}; d.opens = {}; d.saved = []; d.hist = []; save(); route(); } }
});

/* ---------- search box and suggestions ---------- */
const input = $("#q"), sugg = $("#sugg");
let suggItems = [], suggIndex = -1;
function closeSugg() { sugg.classList.remove("open"); suggIndex = -1; }
function paintSugg() { [...sugg.children].forEach((b, k) => b.classList.toggle("on", k === suggIndex)); }
input.addEventListener("input", () => {
  const q = input.value.trim().toLowerCase();
  suggItems = q ? ARTICLES.map((a, i) => [a, i]).filter((p) => p[0].title.toLowerCase().includes(q)).slice(0, 6) : [];
  if (!suggItems.length) { closeSugg(); return; }
  sugg.innerHTML = suggItems.map((p) => `<button type="button" data-i="${p[1]}">${esc(p[0].title)} <span>(${esc(p[0].category)})</span></button>`).join("");
  suggIndex = -1;
  sugg.classList.add("open");
});
input.addEventListener("keydown", (e) => {
  if (!sugg.classList.contains("open")) return;
  if (e.key === "ArrowDown") { suggIndex = (suggIndex + 1) % suggItems.length; paintSugg(); e.preventDefault(); }
  else if (e.key === "ArrowUp") { suggIndex = suggIndex <= 0 ? suggItems.length - 1 : suggIndex - 1; paintSugg(); e.preventDefault(); }
  else if (e.key === "Escape") closeSugg();
  else if (e.key === "Enter" && suggIndex >= 0) { e.preventDefault(); location.hash = "#/article/" + suggItems[suggIndex][1]; input.blur(); }
});
sugg.addEventListener("mousedown", (e) => e.preventDefault());
sugg.addEventListener("click", (e) => { const b = e.target.closest("button"); if (b) { location.hash = "#/article/" + b.dataset.i; input.blur(); } });
input.addEventListener("blur", () => setTimeout(closeSugg, 150));
$("#form").addEventListener("submit", (e) => {
  e.preventDefault();
  closeSugg();
  const q = input.value.trim();
  location.hash = q ? "#/search/" + encodeURIComponent(q) : "#/browse";
  input.blur();
});


/* ---------- login: the same lamp scene as the desktop app, accounts kept in this browser ---------- */
const ACC_KEY = "searchit.accounts", SESSION_KEY = "searchit.session", ITER = 100000;
const loginEl = $("#login"), lampBtn = $("#lampBtn");
const auUser = $("#auUser"), auEmail = $("#auEmail"), auPass = $("#auPass"), auMsg = $("#auMsg"), auGo = $("#auGo");
let registerMode = false;

function loadAccounts() { try { return JSON.parse(localStorage.getItem(ACC_KEY)) || {}; } catch (e) { return {}; } }
function saveAccounts(a) { try { localStorage.setItem(ACC_KEY, JSON.stringify(a)); return true; } catch (e) { return false; } }
const toB64 = (buf) => btoa(String.fromCharCode(...new Uint8Array(buf)));
const fromB64 = (s) => Uint8Array.from(atob(s), (c) => c.charCodeAt(0));
async function hashPw(pw, salt, iter) {
  const key = await crypto.subtle.importKey("raw", new TextEncoder().encode(pw), "PBKDF2", false, ["deriveBits"]);
  return toB64(await crypto.subtle.deriveBits({ name: "PBKDF2", hash: "SHA-256", salt, iterations: iter }, key, 256));
}
function sameText(a, b) {
  if (a.length !== b.length) return false;
  let d = 0;
  for (let i = 0; i < a.length; i++) d |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return d === 0;
}
function findAccount(idf) {
  const accts = loadAccounts(), k = idf.toLowerCase();
  return accts[k] || Object.values(accts).find((a) => (a.email || "").toLowerCase() === k) || null;
}
function setMsg(text, bad) { auMsg.textContent = text; auMsg.className = "msg" + (text ? (bad ? " err" : " ok") : ""); }

/* ----- the lamp scene (canvas port of LampScene.java; sizes are in "units" = height / 900) ----- */
const cv = $("#scene"), ctx = cv.getContext("2d");
const THEMES = ["#38bdf8", "#a78bfa", "#f472b6", "#2dd4bf"];
const THEME_RGB = THEMES.map((h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16)));
let themeIdx = -1, theme = THEME_RGB[0], lit = false, busy = false, glow = 0, pullAmt = 0, tickV = 0, lastT = 0, raf = 0;

function seeded(seed) {
  return () => { seed |= 0; seed = (seed + 0x6D2B79F5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
}
const rnd = seeded(11);
const dots = Array.from({ length: 30 }, () => ({ x: rnd(), y: rnd(), r: 6 + rnd() * 40, sp: 0.0004 + rnd() * 0.0012, ph: rnd() * 6.28, ring: Math.floor(rnd() * 3) === 0 }));

const rgba = (c, a) => `rgba(${c[0]},${c[1]},${c[2]},${Math.max(0, Math.min(1, a))})`;
const hexRgb = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
const mixC = (a, b, t) => { t = Math.max(0, Math.min(1, t)); return [0, 1, 2].map((i) => Math.round(a[i] + (b[i] - a[i]) * t)); };
const rgbStr = (c) => `rgb(${c[0]},${c[1]},${c[2]})`;
const C = { dark1: hexRgb("#1b2238"), dark2: hexRgb("#0e1324"), leg: hexRgb("#2a3552"), pole: hexRgb("#8f9db8"), hub: hexRgb("#aab6cc"), white: [255, 255, 255] };

/* phone (portrait): the lamp sits on the left side and shrinks to fit above the card, so it can always be touched */
let uPort = null;
function portraitTarget() {
  const w = cv.clientWidth, h = cv.clientHeight;
  const base = Math.min(w / 460, h / 900) * 0.8;
  if (!lit) return base;
  const top = document.querySelector(".lcard").getBoundingClientRect().top;
  return Math.max(0.34, Math.min(base, (top - 14) / 505));
}
function geom() {
  const w = cv.clientWidth, h = cv.clientHeight, portrait = h > w;
  if (!portrait) return { w, h, u: h / 900, cx: w * 0.26, portrait, yo: 0 };
  if (uPort === null) uPort = portraitTarget();
  const u = uPort;
  return { w, h, u, cx: Math.max(w * 0.27, 125 * u + 8), portrait, yo: -60 * u };
}
function cordLen(u) { return (170 + 45 * pullAmt) * u; }
function hitLamp(x, y) {
  const g = geom(), u = g.u, cx = g.cx, pad = 8;
  y -= g.yo;
  const inShade = x >= cx - 115 * u - pad && x <= cx + 115 * u + pad && y >= 140 * u - pad && y <= 340 * u + pad;
  const cordX = cx + 24 * u, bottom = 336 * u + cordLen(u) + 24 * u;
  const inCord = x >= cordX - 18 * u - pad && x <= cordX + 18 * u + pad && y >= 330 * u && y <= bottom + pad;
  return inShade || inCord;
}

function animate(ms, fn) {
  const t0 = performance.now();
  const f = (now) => { const t = Math.min(1, (now - t0) / ms); fn(1 - Math.pow(1 - t, 3), t); if (t < 1) requestAnimationFrame(f); };
  requestAnimationFrame(f);
}

function pullCord() {
  if (busy) return;
  busy = true;
  animate(380, (e, t) => { pullAmt = Math.sin(Math.PI * t); });
  lit = !lit;
  if (lit) {
    themeIdx = (themeIdx + 1) % THEMES.length;
    theme = THEME_RGB[themeIdx];
    loginEl.style.setProperty("--acc", THEMES[themeIdx]);
    if (window.matchMedia("(hover: hover)").matches) setTimeout(() => { if (lit) auUser.focus({ preventScroll: true }); }, 400);
  }
  loginEl.classList.toggle("lit", lit);
  const from = glow, to = lit ? 1 : 0;
  animate(lit ? 900 : 600, (e) => { glow = from + (to - from) * e; });
  setTimeout(() => { busy = false; }, 1000);
}
cv.addEventListener("pointerdown", (e) => { const r = cv.getBoundingClientRect(); if (hitLamp(e.clientX - r.left, e.clientY - r.top)) pullCord(); });
cv.addEventListener("pointermove", (e) => { const r = cv.getBoundingClientRect(); cv.style.cursor = hitLamp(e.clientX - r.left, e.clientY - r.top) ? "pointer" : "default"; });
lampBtn.addEventListener("click", pullCord);

function draw() {
  const g = geom(), w = g.w, h = g.h, u = g.u, cx = g.cx;
  const dpr = window.devicePixelRatio || 1;
  if (cv.width !== Math.round(w * dpr) || cv.height !== Math.round(h * dpr)) { cv.width = Math.round(w * dpr); cv.height = Math.round(h * dpr); }
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  const shadeTop = 160 * u, shadeBottom = 330 * u, floor = 800 * u;

  // room
  let gr = ctx.createLinearGradient(0, 0, 0, h);
  gr.addColorStop(0, "#060914"); gr.addColorStop(1, "#0b1020");
  ctx.fillStyle = gr; ctx.fillRect(0, 0, w, h);
  ctx.save(); ctx.translate(0, g.yo);
  if (glow > 0.01) {
    gr = ctx.createRadialGradient(cx, 300 * u, 0, cx, 300 * u, 720 * u);
    gr.addColorStop(0, rgba(theme, 0.333 * glow)); gr.addColorStop(1, rgba(theme, 0));
    ctx.fillStyle = gr; ctx.fillRect(0, 0, w, h);
  }

  // floating light circles
  const k = 0.18 + 0.82 * glow;
  for (const d of dots) {
    const x = d.x * w + Math.sin(tickV * 0.6 + d.ph) * 14, y = d.y * h, r = d.r * u;
    ctx.beginPath(); ctx.arc(x, y, r, 0, 6.2832);
    if (d.ring) { ctx.strokeStyle = rgba(theme, 0.275 * k); ctx.lineWidth = 1.4; ctx.stroke(); }
    else { ctx.fillStyle = rgba(theme, 0.133 * k); ctx.fill(); }
  }

  // light cone, floor pool and halo
  if (glow > 0.01) {
    ctx.beginPath();
    ctx.moveTo(cx - 105 * u, shadeBottom); ctx.lineTo(cx + 105 * u, shadeBottom);
    ctx.lineTo(cx + 430 * u, floor); ctx.lineTo(cx - 430 * u, floor); ctx.closePath();
    gr = ctx.createLinearGradient(0, shadeBottom, 0, floor);
    gr.addColorStop(0, rgba(theme, 0.41 * glow)); gr.addColorStop(1, rgba(theme, 0.031 * glow));
    ctx.fillStyle = gr; ctx.fill();

    ctx.save(); ctx.translate(cx, floor); ctx.scale(1, 0.16);
    gr = ctx.createRadialGradient(0, 0, 0, 0, 0, 420 * u);
    gr.addColorStop(0, rgba(theme, 0.43 * glow)); gr.addColorStop(1, rgba(theme, 0));
    ctx.fillStyle = gr; ctx.fillRect(-420 * u, -420 * u, 840 * u, 840 * u);
    ctx.restore();

    gr = ctx.createRadialGradient(cx, shadeBottom - 40 * u, 0, cx, shadeBottom - 40 * u, 260 * u);
    gr.addColorStop(0, rgba(theme, 0.37 * glow)); gr.addColorStop(1, rgba(theme, 0));
    ctx.fillStyle = gr; ctx.fillRect(cx - 260 * u, shadeBottom - 300 * u, 520 * u, 520 * u);
  }

  // legs, pole, hub
  ctx.lineCap = "round"; ctx.lineJoin = "round"; ctx.setLineDash([]);
  ctx.lineWidth = 7 * u; ctx.strokeStyle = rgbStr(C.leg);
  ctx.beginPath();
  ctx.moveTo(cx, 620 * u); ctx.lineTo(cx - 130 * u, floor);
  ctx.moveTo(cx, 620 * u); ctx.lineTo(cx + 