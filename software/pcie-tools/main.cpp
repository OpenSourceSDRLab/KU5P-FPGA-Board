#include "mainwindow.h"
#include <QGuiApplication>
#include <QApplication>
#include "pcie_test.h"
#include <QGuiApplication>

int main(int argc, char *argv[])
{
    QApplication a(argc, argv);
    MainWindow w;

    w.setWindowTitle("OpenSourceSDRLab PCIe XDMA speed test tool");
    w.show();
    return a.exec();
}
