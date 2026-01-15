#pragma once

#include <QObject>
#include <QStringList>

class ControlRoomBackend : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QStringList networkInterfaces READ networkInterfaces NOTIFY networkInterfacesChanged)

public:
    explicit ControlRoomBackend(QObject* parent = nullptr);

    QStringList networkInterfaces() const;

signals:
    void networkInterfacesChanged();

private:
    QStringList m_networkInterfaces;
};
