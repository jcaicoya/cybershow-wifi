#include "LiveDnsUdpReceiver.h"
#include <QDateTime>

static qint64 nowMs() { return QDateTime::currentMSecsSinceEpoch(); }

LiveDnsUdpReceiver::LiveDnsUdpReceiver(QObject* parent)
    : QObject(parent)
{
    connect(&m_sock, &QUdpSocket::readyRead, this, &LiveDnsUdpReceiver::onReadyRead);
}

bool LiveDnsUdpReceiver::start(quint16 port)
{
    stop();

    const bool ok = m_sock.bind(QHostAddress::AnyIPv4, port, QUdpSocket::ShareAddress);
    m_running = ok;
    m_port = ok ? port : 0;

    return ok;
}

void LiveDnsUdpReceiver::stop()
{
    if (m_sock.isOpen())
        m_sock.close();
    m_running = false;
    m_port = 0;
    m_lastSeenMs.clear();
}

QString LiveDnsUdpReceiver::normalizeDomain(const QString& raw)
{
    QString s = raw.trimmed().toLower();
    s.remove('\r');
    s.remove('\n');
    while (s.endsWith('.')) s.chop(1);
    return s;
}

// Show-friendly: keep last 2 labels (sub.api.google.com -> google.com)
// Not perfect for co.uk, but good enough for a stage demo.
QString LiveDnsUdpReceiver::simplifyLabel(const QString& domain)
{
    const auto parts = domain.split('.', Qt::SkipEmptyParts);
    if (parts.size() >= 2)
        return parts[parts.size() - 2] + "." + parts[parts.size() - 1];
    return domain;
}

void LiveDnsUdpReceiver::onReadyRead()
{
    while (m_sock.hasPendingDatagrams()) {
        QByteArray buf;
        buf.resize(int(m_sock.pendingDatagramSize()));
        m_sock.readDatagram(buf.data(), buf.size());

        const QString domain = normalizeDomain(QString::fromUtf8(buf));
        if (domain.isEmpty())
            continue;

        const QString label = simplifyLabel(domain);

        // Rate-limit: same label at most every 250ms
        const qint64 t = nowMs();
        const qint64 last = m_lastSeenMs.value(label, 0);
        if (t - last < 250)
            continue;
        m_lastSeenMs[label] = t;

        // Intensity heuristic: more subdomains => slightly higher
        int intensity = 1 + domain.count('.');
        if (intensity < 1) intensity = 1;
        if (intensity > 5) intensity = 5;

        emit domainSeen(label, intensity);
    }
}
