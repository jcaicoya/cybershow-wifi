#pragma once
#include <QObject>
#include <QTimer>
#include "LiveDnsUdpReceiver.h"

class ControlRoomBackend : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int connectedDevices READ connectedDevices NOTIFY connectedDevicesChanged)
    Q_PROPERTY(int destinations READ destinations NOTIFY destinationsChanged)

public:
    explicit ControlRoomBackend(QObject* parent = nullptr);

    int connectedDevices() const { return m_connectedDevices; }
    int destinations() const { return m_destinations; }

    // Show controls
    Q_INVOKABLE void resetShow();
    Q_INVOKABLE void boost();
    Q_INVOKABLE void sendUdpTestBurst();

signals:
    void connectedDevicesChanged();
    void destinationsChanged();

    void trafficEvent(QString label, int intensity);
    void toast(QString msg);

private:
    void emitTraffic(const QString& label, int intensity);

    bool m_boostActive = false;
    QTimer m_boostTimer;

    LiveDnsUdpReceiver m_live;

    int m_connectedDevices = 0;
    int m_destinations = 0;

    const quint16 m_livePort = 5555;
};
