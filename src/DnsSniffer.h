#ifndef DNSSNIFFER_H
#define DNSSNIFFER_H

#include <QObject>
#include <QString>
#include <thread>
#include "PcapLiveDevice.h"

class DnsSniffer : public QObject
{
    Q_OBJECT
public:
    explicit DnsSniffer(QObject *parent = nullptr);
    ~DnsSniffer();

    bool start(const std::string& interfaceIp);
    void stop();

signals:
    void domainSeen(const QString& domain, int intensity);

private:
    static void packetCaptureLoop(pcpp::PcapLiveDevice* device, DnsSniffer* sniffer);
    static void onPacket(pcpp::RawPacket* rawPacket, pcpp::PcapLiveDevice* dev, void* cookie);

    pcpp::PcapLiveDevice* m_device;
    std::thread m_captureThread;
    bool m_stop;
};

#endif // DNSSNIFFER_H
