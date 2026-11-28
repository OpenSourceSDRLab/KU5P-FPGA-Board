#ifndef PCIE_SPEED_H
#define PCIE_SPEED_H

#include <QObject>
#include <QString>
#include <QTimer>
#include <QTime>
#include <QtGlobal>
#include "pcie_dev.h"

class PcieSpeed : public QObject
{
    Q_OBJECT

    /* Property exposed to QML objects */
    Q_PROPERTY(int pcie_rd_rate READ get_rd_rate NOTIFY pcieReadRateChanged)
    Q_PROPERTY(int pcie_wr_rate READ get_wr_rate NOTIFY pcieWriteRateChanged)

public:
    PcieSpeed(QObject *parent = 0);
    ~PcieSpeed();

    /* Interface exposed to QML objects */
    Q_INVOKABLE void pcie_read_btnclk(void);    //Read rate test
    Q_INVOKABLE void pcie_write_btnclk(void);   //Write rate test

private:
    QTimer *qtime_h2c;
    QTimer *qtime_c2h;
    unsigned int rd_rate;
    unsigned int wr_rate;

    unsigned int get_rd_rate() {return rd_rate;}  //Get the read rate
    unsigned int get_wr_rate() {return wr_rate;}  //Get the write rate

private slots:
    void rd_rate_test();
    void wr_rate_test();

public:
    unsigned int c2h_transfer_size;
    unsigned int h2c_transfer_size;

signals:
    void pcieReadRateChanged(void);  //Read rate changed
    void pcieWriteRateChanged(void); //Write rate changed
};

#endif // PCIE_SPEED_H
