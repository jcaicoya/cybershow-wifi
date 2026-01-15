#include "ControlRoomBackend.h"
#include "PcapLiveDeviceList.h"

ControlRoomBackend::ControlRoomBackend(QObject* parent)
    : QObject(parent)
{
    const std::vector<pcpp::PcapLiveDevice*>& devList = pcpp::PcapLiveDeviceList::getInstance().getPcapLiveDevicesList();

    m_networkInterfaces.append("Available Network Interfaces:");
    for (pcpp::PcapLiveDevice* dev : devList)
    {
        QString interfaceString = QString("-> %1, IP: %2")
            .arg(QString::fromStdString(dev->getName()))
            .arg(dev->getIPv4Address().toString().c_str());
        m_networkInterfaces.append(interfaceString);
    }
}

QStringList ControlRoomBackend::networkInterfaces() const
{
    return m_networkInterfaces;
}

