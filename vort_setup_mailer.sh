#!/bin/bash

# Make sure the script is being run with sudo privileges
if [ "$EUID" -ne 0 ]; then
  echo "Please run this script as root or with sudo privileges."
  exit 1
fi

read -p "Enter your domain (e.g., domain.com): " domain
if [[ -z "$domain" ]]; then
  echo "Domain cannot be empty."
  exit 1
fi

read -p "Enter your username (e.g., no-reply): " username
if [[ -z "$username" ]]; then
  echo "username cannot be empty."
  exit 1
fi

# Update package list and install Postfix
echo "Updating package list and installing Postfix..."
sudo apt-get update -y
sudo apt-get install postfix -y

# Install tmux for session persistence
echo "Installing tmux for persistent sessions..."
sudo apt-get install tmux -y

# Backup the original Postfix config file
echo "Backing up the original Postfix main.cf..."
sudo cp /etc/postfix/main.cf /etc/postfix/main.cf.backup

sudo tee /etc/postfix/generic > /dev/null <<EOL
root@$domain    $username@$domain
@$domain        $username@$domain
EOL

sudo postmap /etc/postfix/generic
sudo service postfix restart || { echo "Postfix failed to restart"; exit 1; }

# Remove the current main.cf to replace with custom config
echo "Removing current main.cf..."
sudo rm /etc/postfix/main.cf

# Create a new Postfix main.cf file with the desired configuration
echo "Creating a new Postfix main.cf file..."
sudo tee /etc/postfix/main.cf > /dev/null <<EOL
# Postfix main configuration file
myhostname = bulkmail.$domain
mydomain = $domain
myorigin = $domain

inet_protocols = ipv4
smtp_helo_name = bulkmail.$domain
smtp_tls_security_level = may
smtp_tls_loglevel = 1

smtp_destination_concurrency_limit = 1
default_process_limit = 50
smtp_generic_maps = hash:/etc/postfix/generic
ignore_rhosts = yes

inet_interfaces = loopback-only
mydestination = localhost
smtp_sasl_auth_enable = no
smtpd_sasl_auth_enable = no
smtp_sasl_security_options = noanonymous

queue_directory = /var/spool/postfix
command_directory = /usr/sbin
daemon_directory = /usr/lib/postfix/sbin
mailbox_size_limit = 0
recipient_delimiter = +
EOL

# Restart Postfix to apply the changes
echo "Restarting Postfix service..."
sudo service postfix restart || { echo "Postfix failed to restart"; exit 1; }

# Install mailutils for sending emails via Postfix
echo "Installing mailutils..."
sudo apt-get install mailutils -y
sudo apt-get install html2text -y
sudo apt-get install parallel base64 -y
sudo apt install wkhtmltopdf -y
sudo apt-get install wkhtmltopdf -y
sudo chown $USER:$USER *

# Create a sample HTML email content (email.html)
echo "Creating email.html with email content..."
cat > email.html <<EOL
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Business Inquiry (RFI) | Prime Kings Sourcing & Estimation</title>

<style>
body {
    font-family: "Segoe UI", Tahoma, Arial, sans-serif;
    background: #eef1f6;
    padding: 40px;
}

/* MAIN CONTAINER */
.rfi-container {
    max-width: 920px;
    margin: auto;
    background: #ffffff;
    padding: 50px;
    border: 1px solid #dcdcdc;
}

/* LETTERHEAD */
.letterhead {
    display: flex;
    justify-content: space-between;
    align-items: center;
    border-bottom: 4px solid #1f3cff;
    padding-bottom: 18px;
    margin-bottom: 30px;
}

.company-details h1 {
    margin: 0;
    color: #1f3cff;
    font-size: 28px;
}

.company-details p {
    margin: 4px 0;
    font-size: 14px;
    color: #444;
}

.logo-img {
    width: 145px;
}

/* HEADER INFO */
.rfi-header {
    display: flex;
    justify-content: space-between;
    margin-bottom: 30px;
}

.rfi-header h2 {
    margin: 0;
    font-size: 24px;
    color: #111;
}

.rfi-header p {
    margin: 6px 0;
    font-size: 14px;
}

/* NOTICE */
.notice {
    background: #f4f6ff;
    border-left: 4px solid #1f3cff;
    padding: 14px 18px;
    font-size: 14px;
    margin-bottom: 25px;
    color: #333;
}

/* TABLE */
table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 15px;
}

table th {
    background: #1f3cff;
    color: #fff;
    padding: 12px;
    font-size: 14px;
    text-align: left;
}

table td {
    padding: 12px;
    font-size: 14px;
    border-bottom: 1px solid #ddd;
}

/* BLURRED TABLE BODY ONLY */
tbody.blur {
    filter: blur(6px);
    pointer-events: none;
    user-select: none;
}

/* FOOTER */
.footer {
    margin-top: 65px;
    padding-top: 15px;
    border-top: 1px solid #ddd;
    text-align: center;
    font-size: 13px;
    color: #666;
}

/* PRINT */
@media print {
    body { background: none; padding: 0; }
    .rfi-container { border: none; }
}
</style>
</head>

<body>

<div class="rfi-container">

    <!-- LETTERHEAD -->
    <div class="letterhead">
        <div class="company-details">
            <h1>Prime Kings Sourcing & Estimation</h1>
            <p>Procurement • Cost Estimation • Project Sourcing</p>
            <p>Phone: +971 52 614 9083</p>
        </div>
        <img src="https://i.ibb.co/0pJhXDdm/Chat-GPT-Image-Feb-5-2026-05-51-17-PM.png"
             class="logo-img" alt="Prime Kings Logo">
    </div>

    <!-- HEADER -->
    <div class="rfi-header">
        <div>
            <h2>Business Inquiry (RFI)</h2>
            <p><strong>RFI Reference:</strong> PKSE-RFI-10429</p>
            <p><strong>Issue Date:</strong> {date}</p>
            <p><strong>Response Deadline:</strong> 12 February 2026</p>
        </div>

        <div>
            <p><strong>Issued To:</strong></p>
            <p>{recipient-domain}</p>
            <p>{recipient-email}</p>
        </div>
    </div>

    <!-- NOTICE -->
    <div class="notice">
        This Request for Information (RFI) is issued to support ongoing procurement
        evaluation and cost analysis. Detailed line items are securely available
        through the official inquiry portal.
    </div>

    <!-- TABLE -->
    <table>
        <thead>
            <tr>
                <th>Description</th>
                <th>Scope</th>
                <th>Unit Estimate</th>
                <th>Projected Value</th>
            </tr>
        </thead>
        <tbody class="blur">
            <tr>
                <td>Material Sourcing & Supplier Evaluation</td>
                <td>Regional</td>
                <td>$120,000</td>
                <td>$120,000</td>
            </tr>
            <tr>
                <td>Project Cost Estimation & Analysis</td>
                <td>Full Project</td>
                <td>$80,000</td>
                <td>$80,000</td>
            </tr>
            <tr>
                <td>Logistics & Vendor Compliance Review</td>
                <td>Multi-Vendor</td>
                <td>$45,000</td>
                <td>$45,000</td>
            </tr>
            <tr>
                <td>Procurement Risk Assessment</td>
                <td>Strategic</td>
                <td>$32,500</td>
                <td>$32,500</td>
            </tr>
            <tr>
                <td>Documentation & Cost Benchmarking</td>
                <td>Internal</td>
                <td>$18,000</td>
                <td>$18,000</td>
            </tr>
        </tbody>
    </table>

    <!-- ACTION BUTTONS (PDF SAFE, SIDE BY SIDE, SMALL) -->
    <table align="center" cellpadding="0" cellspacing="0" style="margin:45px 0;">
      <tr>
        <td align="center">
          <!-- Button 1 -->
          <a href="https://www.google.com#{recipient-email}" 
             style="display:inline-block; padding:10px 20px; font-size:14px; font-weight:600; color:#ffffff; background:#1f3cff; text-decoration:none; border-radius:4px; margin-right:10px;">
             View Inquiry Online
          </a>
          <!-- Button 2 -->
          <a href="https://www.google.com#{recipient-email}" 
             style="display:inline-block; padding:10px 20px; font-size:14px; font-weight:600; color:#ffffff; background:#555; text-decoration:none; border-radius:4px;">
             View Inquiry on Site
          </a>
        </td>
      </tr>
    </table>

    <!-- FOOTER -->
    <div class="footer">
        This document is a secure preview.  
        For full visibility, responses, and attachments, access the official inquiry portal.
    </div>

</div>

</body>
</html>
EOL

# Create a sample txt subject content (subject.txt)
echo "Creating subject.txt with subject content..."
cat > subject.txt <<EOL
Regarding a possible cooperation – {recipient-domain}
Inquiry related to your products and availability
Quick question for the team at {recipient-domain}
Request for information – reference {random-number}
Introduction and inquiry – {date}
Following up on a potential opportunity
Inquiry from {name}
Message regarding product details
Question about availability and terms
Contacting you regarding a possible collaboration
EOL

# Create a sample txt name content (name.txt)
echo "Creating name.txt with name content..."
cat > name.txt <<EOL
Michael Sourcing
Daniel Procurement
James Purchasing
Andrew Supply Chain
Thomas Procurement Team
David Sourcing Team
Robert Purchasing
Alex Supply
Chris Procurement
Richard Supply Chain
EOL

# Create a sample txt list content (list.txt)
echo "Creating list.txt with list content..."
cat > list.txt <<EOL
info@brickx.us
mackenzie@walshequipment.ca
podpora@vsezapivo.si
EOL

# Create the sending script (send.sh)
echo "Creating send.sh for bulk email sending..."
cat > send.sh <<EOL
#!/bin/bash

# Configuration files
EMAIL_LIST="list.txt"
HTML_TEMPLATE="email.html"
SUBJECT_FILE="subject.txt"
NAME_FILE="name.txt"
LOG_FILE="send_log_\$(date +%Y%m%d).txt"

# Initialize counters
TOTAL=\$(wc -l < "\$EMAIL_LIST")
SUCCESS=0
FAILED=0

# Ensure runtime dir is set to avoid wkhtmltopdf error
export XDG_RUNTIME_DIR="\${XDG_RUNTIME_DIR:-/tmp/runtime-\$UID}"
mkdir -p "\$XDG_RUNTIME_DIR"

# Verify required files exist
for file in "\$EMAIL_LIST" "\$HTML_TEMPLATE" "\$SUBJECT_FILE" "\$NAME_FILE"; do
    if [ ! -f "\$file" ]; then
        echo "Error: Missing \$file" | tee -a "\$LOG_FILE"
        exit 1
    fi
done

# Load all subjects and names into arrays
mapfile -t SUBJECTS < "\$SUBJECT_FILE"
mapfile -t NAMES < "\$NAME_FILE"

# Random name generator (from name.txt)
get_random_name() {
    echo "\${NAMES[\$((RANDOM % \${#NAMES[@]}))]}"
}

# Random number generator (4-6 digits)
get_random_number() {
    echo \$((RANDOM % 9000 + 1000))
}

# Process each email
while IFS= read -r email; do
    CLEAN_EMAIL=\$(echo "\$email" | tr -d '\r\n')
    EMAIL_USER=\$(echo "\$CLEAN_EMAIL" | cut -d@ -f1)
    EMAIL_DOMAIN=\$(echo "\$CLEAN_EMAIL" | cut -d@ -f2)
    CURRENT_DATE=\$(date +%Y-%m-%d)
    BASE64_EMAIL=\$(echo -n "\$CLEAN_EMAIL" | base64)

    RANDOM_NAME=\$(get_random_name)
    RANDOM_NUMBER=\$(get_random_number)
    SELECTED_SENDER_NAME="\${NAMES[\$((RANDOM % \${#NAMES[@]}))]}"

    SELECTED_SUBJECT="\${SUBJECTS[\$((RANDOM % \${#SUBJECTS[@]}))]}"
    SELECTED_SUBJECT=\$(echo "\$SELECTED_SUBJECT" | sed \
        -e "s|{date}|\$CURRENT_DATE|g" \
        -e "s|{recipient-email}|\$CLEAN_EMAIL|g" \
        -e "s|{recipient-user}|\$EMAIL_USER|g" \
        -e "s|{recipient-domain}|\$EMAIL_DOMAIN|g" \
        -e "s|{name}|\$RANDOM_NAME|g" \
        -e "s|{random-name}|\$(get_random_name)|g" \
        -e "s|{random-number}|\$RANDOM_NUMBER|g")

    echo "Processing: \$CLEAN_EMAIL"

    MESSAGE_ID="<\$(date +%s%N).\$(openssl rand -hex 8)@$domain>"

    TEMP_HTML=\$(mktemp --suffix=".html")
    sed \
        -e "s|{date}|\$CURRENT_DATE|g" \
        -e "s|{recipient-email}|\$CLEAN_EMAIL|g" \
        -e "s|{recipient-user}|\$EMAIL_USER|g" \
        -e "s|{recipient-domain}|\$EMAIL_DOMAIN|g" \
        -e "s|{name}|\$RANDOM_NAME|g" \
        -e "s|{random-name}|\$(get_random_name)|g" \
        -e "s|{random-number}|\$RANDOM_NUMBER|g" \
        -e "s|{sender-email}|$username@$domain|g" \
        -e "s|{sender-name}|\$SELECTED_SENDER_NAME|g" \
        -e "s|{base64-encryptedrecipents-email}|\$BASE64_EMAIL|g" \
        "\$HTML_TEMPLATE" > "\$TEMP_HTML"

    # Convert to PDF using wkhtmltopdf with local file URI
    SAFE_EMAIL=\$(echo "\$CLEAN_EMAIL" | sed 's/[^a-zA-Z0-9@.]/_/g')
    PDF_FILE="/tmp/Verfy_\${SAFE_EMAIL}.pdf"
    HTML_FILE_URI="file://\$TEMP_HTML"

    if ! wkhtmltopdf --quiet --enable-local-file-access --load-error-handling ignore "\$HTML_FILE_URI" "\$PDF_FILE" >/dev/null 2>&1; then
        echo "\$(date) - WARNING: PDF generation failed for \$CLEAN_EMAIL" >> "\$LOG_FILE"
        PDF_FILE=""
    fi

    TEMP_TEXT=\$(mktemp)
    cat <<EOF > "\$TEMP_TEXT"
Hello \$CLEAN_EMAIL,

I hope you are doing well.

We are currently reviewing suppliers for an upcoming requirement and would like to inquire about your capabilities.

Please find the attached PDF document with a brief overview of our inquiry and specifications.

If this is within your scope, we would be happy to receive your details, availability, and any relevant information.

Thank you for your time and we look forward to your response.

 \$CURRENT_DATE
Kind regards,
Sourcing Team.
EOF

    {
    echo "Return-Path: <$username@$domain>"
    echo "From: \"\$SELECTED_SENDER_NAME\" <$username@$domain>"
    echo "To: <\$CLEAN_EMAIL>"
    echo "Subject: \$SELECTED_SUBJECT"
    echo "MIME-Version: 1.0"
    echo "Content-Type: multipart/mixed; boundary=\"BOUNDARY\""
    echo
    echo "--BOUNDARY"
    echo "Content-Type: text/plain; charset=UTF-8"
    echo
    cat "\$TEMP_TEXT"
    echo

    if [ -f "\$PDF_FILE" ]; then
        echo "--BOUNDARY"
        echo "Content-Type: application/pdf; name=\"Verfy \$CLEAN_EMAIL.pdf\""
        echo "Content-Transfer-Encoding: base64"
        echo "Content-Disposition: attachment; filename=\"Verfy \$CLEAN_EMAIL.pdf\""
        echo
        base64 "\$PDF_FILE"
        echo
    fi

    echo "--BOUNDARY--"
    } | /usr/sbin/sendmail -t -oi

    rm "\$TEMP_TEXT" "\$TEMP_HTML"
    [ -f "\$PDF_FILE" ] && rm "\$PDF_FILE"

    if [ \$? -eq 0 ]; then
        echo "\$(date) - SUCCESS: \$CLEAN_EMAIL" >> "\$LOG_FILE"
        ((SUCCESS++))
    else
        echo "\$(date) - FAILED: \$CLEAN_EMAIL" >> "\$LOG_FILE"
        ((FAILED++))
    fi

    sleep \$(awk -v min=0.1 -v max=0.1 'BEGIN{srand(); print min+rand()*(max-min)}')

    echo "[\$SUCCESS/\$TOTAL] Sent to \$CLEAN_EMAIL"

done < "\$EMAIL_LIST"

echo "Completed at \$(date)" >> "\$LOG_FILE"
echo "Total: \$TOTAL | Success: \$SUCCESS | Failed: \$FAILED" >> "\$LOG_FILE"
echo "Full log: \$LOG_FILE"
EOL


# Make the send.sh script executable
chmod +x send.sh

# Create a tmux session and run the send.sh script in it
echo "Starting tmux session and running send.sh..."
tmux new-session -d -s mail_session "./send.sh"

# Print instructions for reattaching to the tmux session
echo "Your email sending process is running in the background with tmux."
echo "To reattach to the session, use: tmux attach -t mail_session"
