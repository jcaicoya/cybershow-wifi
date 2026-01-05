#include "ControlRoomBackend.h"
#include <QtGlobal>
#include <QUdpSocket>
#include <QTimer>
#include <QHostAddress>

ControlRoomBackend::ControlRoomBackend(QObject* parent)
    : QObject(parent)
{
    // Live wiring: when a domain is seen, emit a traffic event for QML
    connect(&m_live, &LiveDnsUdpReceiver::domainSeen, this,
            [this](const QString& label, int intensity) {
                // First event implies "someone is connected" (our own device)
                if (m_connectedDevices == 0) {
                    m_connectedDevices = 1;
                    emit connectedDevicesChanged();
                    emit toast("DEVICE CONNECTED (LIVE)");
                }
                emitTraffic(label, intensity);
            });

    // Boost timer
    m_boostTimer.setSingleShot(true);
    connect(&m_boostTimer, &QTimer::timeout, this, [this]{
        m_boostActive = false;
        emit toast("BOOST OFF");
    });

    // Start listening immediately (always LIVE)
    const bool ok = m_live.start(m_livePort);
    if (ok) emit toast(QString("LIVE LISTENING :%1").arg(m_livePort));
    else emit toast(QString("LIVE FAILED :%1").arg(m_livePort));
}

void ControlRoomBackend::emitTraffic(const QString& label, int intensity)
{
    int outIntensity = intensity;
    if (m_boostActive)
        outIntensity = qMin(5, outIntensity + 2);

    m_destinations++;
    emit destinationsChanged();
    emit trafficEvent(label.isEmpty() ? "unknown" : label, outIntensity);
}

void ControlRoomBackend::resetShow()
{
    m_connectedDevices = 0;
    m_destinations = 0;
    emit connectedDevicesChanged();
    emit destinationsChanged();
    emit toast("RESET");
}

void ControlRoomBackend::boost()
{
    m_boostActive = true;
    m_boostTimer.start(2500);
    emit toast("BOOST ON");
}

void ControlRoomBackend::sendUdpTestBurst()
{
    // Sends a short scripted sequence to the local UDP listener (127.0.0.1:5555).
    // Useful to verify LIVE visuals without router.
    const QStringList seq = {
        "google.com", "cloudfront.net", "apple.com", "microsoft.com",
        "akamai.net", "github.com", "mozilla.org", "gstatic.com",
        "google.com", "cloudfront.net", "apple.com", "microsoft.com"
    };

    auto* sock = new QUdpSocket(this);

    emit toast("UDP TEST BURST");

    for (int i = 0; i < seq.size(); ++i) {
        const QString domain = seq[i];
        QTimer::singleShot(140 * i, this, [sock, domain]() {
            const QByteArray payload = domain.toUtf8();
            sock->writeDatagram(payload, QHostAddress::LocalHost, 5555);
        });
    }

    QTimer::singleShot(140 * seq.size() + 200, this, [sock]() {
        sock->deleteLater();
    });
}

