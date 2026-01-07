import smtplib
from email.mime.text import MIMEText

def send_verification_email(destinatario, codigo):
    remitente = "tu_correo@gmail.com"
    contraseña = "tu_app_password"
    asunto = "Código de verificación - vËo"
    cuerpo = f"Tu código de verificación es: {codigo}"

    msg = MIMEText(cuerpo)
    msg['From'] = remitente
    msg['To'] = destinatario
    msg['Subject'] = asunto

    with smtplib.SMTP('smtp.gmail.com', 587) as server:
        server.starttls()
        server.login(remitente, contraseña)
        server.send_message(msg)
        print(f"Código enviado a {destinatario}")
