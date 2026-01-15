#include "DnsSniffer.h"
#include "Packet.h"
#include "EthLayer.h"
#include "IPv4Layer.h"
#include "UdpLayer.h"
#include "DnsLayer.h"
#include "PcapFilter.h"
#include "PcapLiveDeviceList.h"
#include <QDebug>

DnsSniffer::DnsSniffer(QObject *parent)
    : QObject(parent)
    , m_device(nullptr)
    , m_stop(false)
{
}

DnsSniffer::~DnsSniffer()
{
    stop();
}

bool DnsSniffer::start(const std::string& interfaceIp)
{
    m_device = pcpp::PcapLiveDeviceList::getInstance().getPcapLiveDeviceByIp(interfaceIp);

    if (m_device == nullptr)
    {
        qWarning() << "Could not find interface with IP address " << QString::fromStdString(interfaceIp);
        return false;
    }

    if (!m_device->open())
    {
        qWarning() << "Could not open device " << m_device->getName();
        return false;
    }

    pcpp::PortFilter dnsFilter(53, pcpp::SRC_OR_DST);
    if (!m_device->setFilter(dnsFilter))
    {
        qWarning() << "Could not set DNS filter";
        m_device->close();
        return false;
    }

    m_stop = false;
    m_captureThread = std::thread(packetCaptureLoop, m_device, this);

    return true;
}

void DnsSniffer::stop()
{
    m_stop = true;
    if (m_device != nullptr)
    {
        m_device->stopCapture();
    }

    if (m_captureThread.joinable())
    {
        m_captureThread.join();
    }

    if (m_device != nullptr)
    {
        m_device->close();
        m_device = nullptr;
    }
}

void DnsSniffer::packetCaptureLoop(pcpp::PcapLiveDevice* device, DnsSniffer* sniffer)
{
    device->startCapture(DnsSniffer::onPacket, sniffer);
    while (!sniffer->m_stop)
    {
        std::this_thread::sleep_for(std::chrono::milliseconds(100));
    }
    device->stopCapture();
}

void DnsSniffer::onPacket(pcpp::RawPacket* rawPacket, pcpp::PcapLiveDevice* dev, void* cookie)
{
    DnsSniffer* sniffer = static_cast<DnsSniffer*>(cookie);
    pcpp::Packet parsedPacket(rawPacket);

    if (parsedPacket.isPacketOfType(pcpp::DNS))
    {
        pcpp::DnsLayer* dnsLayer = parsedPacket.getLayerOfType<pcpp::DnsLayer>();
        if (dnsLayer != nullptr && dnsLayer->getDnsHeader()->queryOrResponse == 0) // It's a query
        {
            pcpp::DnsQuery* query = dnsLayer->getFirstQuery();
            if (query != nullptr)
            {
                QString domain = QString::fromStdString(query->getName());
                emit sniffer->domainSeen(domain, 1);
            }
        }
    }
}
