module laravel

import os
import time

// Mailable is a framework-agnostic email message with Markdown support.
pub struct Mailable {
pub mut:
	to       string
	subject  string
	body     string
	markdown bool
}

// new_mailable creates a plain-text mailable.
pub fn new_mailable(to string, subject string, body string) Mailable {
	return Mailable{ to: to, subject: subject, body: body }
}

// as_markdown flags the body as Markdown for renderers.
pub fn (mut m Mailable) as_markdown() Mailable {
	m.markdown = true
	return m
}

// MailDriver sends mailables.
pub interface MailDriver {
	send(m Mailable) !
}

// LogMailer appends every mailable to a log file. Ideal for local dev.
pub struct LogMailer {
pub:
	path string
}

// new_log_mailer creates a log driver writing to path.
pub fn new_log_mailer(path string) LogMailer {
	return LogMailer{ path: path }
}

// send appends the mailable to the log.
pub fn (m LogMailer) send(mail Mailable) ! {
	line := '${time.now().format_ss()} to=${mail.to} subject=${mail.subject} markdown=${mail.markdown} body=${mail.body}\n'
	existing := os.read_file(m.path) or { '' }
	os.write_file(m.path, existing + line)!
}

// SmtpConfig holds SMTP connection settings.
pub struct SmtpConfig {
pub:
	host     string = '127.0.0.1'
	port     int    = 1025
	username string
	password string
	from     string
}

// SmtpMailer validates config and routes through the log fallback in this
// release. Wire `net.smtp` with real credentials to deliver.
pub struct SmtpMailer {
pub:
	config   SmtpConfig
	fallback LogMailer
}

// new_smtp_mailer creates an SMTP driver with a log fallback path.
pub fn new_smtp_mailer(config SmtpConfig, fallback_path string) SmtpMailer {
	return SmtpMailer{config, new_log_mailer(fallback_path)}
}

// send validates the envelope then records via the fallback log.
pub fn (m SmtpMailer) send(mail Mailable) ! {
	if mail.to == '' {
		return error('mailer: recipient is required')
	}
	if m.config.host == '' {
		return error('mailer: smtp host is required')
	}
	m.fallback.send(mail)!
}

// MailerService dispatches through the configured driver.
pub struct MailerService {
mut:
	driver MailDriver
	sent   int
}

// new_mailer_service wraps a driver.
pub fn new_mailer_service(driver MailDriver) MailerService {
	return MailerService{ driver: driver }
}

// send delivers one mailable and counts it.
pub fn (mut s MailerService) send(mail Mailable) ! {
	s.driver.send(mail)!
	s.sent++
}

// sent_count returns delivered messages this instance.
pub fn (s MailerService) sent_count() int {
	return s.sent
}
