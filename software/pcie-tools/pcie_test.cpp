#include <iostream>
#include "pcie_test.h"
#include "pcie_dev.h"

PcieSpeed::PcieSpeed(QObject *parent) : QObject(parent)
{

    //init PCIe
    if(pcie_init()<0)
    {
        std::cerr<<"ERROR! PCIe init error";
        exit(-1);
    }

    //open PCIe xdma device
    if(pcie_open()<0)
    {
        std::cerr<<"ERROR! PCIe open error";
        exit(-1);
    }

    c2h_transfer_size = 0x800000;
    h2c_transfer_size = 0x800000;

    qtime_c2h = new QTimer(parent);
    qtime_h2c = new QTimer(parent);
    connect(qtime_c2h, SIGNAL(timeout()), this, SLOT(rd_rate_test()));
    connect(qtime_h2c, SIGNAL(timeout()), this, SLOT(wr_rate_test()));
}

PcieSpeed::~PcieSpeed()
{
    delete qtime_c2h;
    delete qtime_h2c;

    pcie_close();
}

void PcieSpeed::rd_rate_test(void)
{
    rd_rate = c2h_transfer_rate(c2h_transfer_size);
    emit pcieReadRateChanged();
}

void PcieSpeed::wr_rate_test(void)
{
    wr_rate = h2c_transfer_rate(h2c_transfer_size);
    emit pcieWriteRateChanged();
}

void PcieSpeed::pcie_read_btnclk(void)
{
    if (!qtime_c2h->isActive())
        qtime_c2h->start(100);
    else
        qtime_c2h->stop();
}

void PcieSpeed::pcie_write_btnclk(void)
{
    if (!qtime_h2c->isActive())
        qtime_h2c->start(100);
    else
        qtime_h2c->stop();
}
