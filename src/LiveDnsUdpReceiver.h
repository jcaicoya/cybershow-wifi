#pragma once
#include <QObject>
#include <QUdpSocket>
#include <QHash>

class LiveDnsUdpReceiver : public QObject {
    Q_OBJECT
public:
    explicit LiveDnsUdpReceiver(QObject* parent = nullptr);

    bool start(quint16 port);
    void stop();
    bool isRunning() const { return m_running; }
    quint16 port() const { return m_port; }

signals:
    void domainSeen(QString label, int intensity);

private slots:
    void onReadyRead();

private:
    static QString normalizeDomain(const QString& raw);
    static QString simplifyLabel(const QString& domain);

    QUdpSocket m_sock;
    bool m_running = false;
    quint16 m_port = 0;

    // Rate-limit per label
    QHash<QString, qint64> m_lastSeenMs;
};
