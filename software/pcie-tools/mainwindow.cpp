#include "mainwindow.h"
#include "./ui_mainwindow.h"
#include <iostream>
#include "pcie_test.h"
#include "pcie_dev.h"

/***********************************************
 * This project must be started as a Release build, otherwise the XDMA device cannot be opened
 * *******************************************/
//Global variables
int xdma_exist_flag;//=1 means XDMA was found, 0 means not scanned yet or scanning/opening failed
unsigned int write_size;//Transfer size of the read channel
unsigned int read_size;//Transfer size of the write channel

QTimer *timer_read;//Timer for the read test
QTimer *timer_write;//Timer for the write test

QTimer *timer_refresh;//Timer that refreshes the displayed results
unsigned int rd_rate;//Read speed in MB
unsigned int wr_rate;//Write speed in MB
int is_reading_flag=0;//Read in progress flag
int is_writing_flag=0;//Write in progress flag

//Main window initialisation: creates the refresh_T timer connected to the refresh_display slot, which periodically shows the measured read and write rates
//and initialises the speed labels of the tool to 0 MB/s
MainWindow::MainWindow(QWidget *parent)
    : QMainWindow(parent)
    , ui(new Ui::MainWindow)
{
    ui->setupUi(this);
    timer_refresh = new QTimer();
    timer_refresh->setInterval(200);//10 ms interval
    connect(timer_refresh, SIGNAL(timeout()), this, SLOT(refresh_display()));
    timer_refresh->start();
    ui->label_2->setText(0);
    ui->label_3->setText(0);
    ui->label_6->setText("Not opened");
}

//Main window destructor: when the window closes, delete the UI and timers and close the PCIe device
MainWindow::~MainWindow()
{
    delete ui;
    delete timer_read;
    delete timer_write;
    delete timer_refresh;
    pcie_close();
}

/************************************************************
 * Before clicking the Open XDMA button, make sure that:
 * 1. the FPGA has been programmed with the XDMA bitstream, or booted an XDMA design from flash;
 * 2. the board is in a PCIe slot;
 * 3. preferably the PC was rebooted after the board was installed.
 * Recommended: program your XDMA design into flash first, plug the board into the PC, then power the PC on
 * *********************************************************/
void MainWindow::on_pushButton_clicked()
{
    if(xdma_exist_flag==0)//If XDMA has not been scanned and opened yet, initialise it
    {
        ui->textBrowser->append("Scanning for PCIe devices......");
        if(pcie_init()<0)//XDMA Initialise; initialisation fails if no device is found
        {
            ui->textBrowser->append("No PCIe device!");
            xdma_exist_flag=0;
        }
        else//XDMA device found
        {
            ui->textBrowser->append("XDMA device found.");
            ui->textBrowser->append("Opening the device...");
            if(pcie_open()<0)//Open the device after XDMA was found; opening failed
            {
                ui->textBrowser->append("Failed to open!");
                xdma_exist_flag=0;
            }
            else//Opened: set xdma_exist_flag to 1 so other functions know XDMA can be used
            {
                ui->textBrowser->append("XDMA Device opened!");
                ui->label_6->setText("XDMA Device ready");
                xdma_exist_flag=1;
                //Set the sizes of the read and write channels
                write_size = 0x800000;
                read_size  = 0x800000;
                //Create two timers: one writes periodically to measure write speed, one reads to measure read speed
                timer_read = new QTimer();
                timer_write = new QTimer();
                //Connect both timers to their periodic timeout handlers
                connect(timer_read, SIGNAL(timeout()), this, SLOT(rd_rate_get()));
                connect(timer_write, SIGNAL(timeout()), this, SLOT(wr_rate_get()));
            }
        }
    }
    else//If already opened, just report it
    {
        ui->textBrowser->append("Already open, not opening again");
    }
}

//Handler of the read test button
void MainWindow::on_pushButton_2_clicked()
{
    if(xdma_exist_flag==0)//If XDMA was never initialised or found
    {
        ui->textBrowser->append("No XDMA device, scan or check first!");
    }
    else//XDMA already scanned and initialised
    {
        if (!timer_read->isActive())//Start the periodic read test timer if it is not active
        {
            timer_read->start(500);//Read timer period 100 ms
            ui->textBrowser->append("Starting read test......");
            is_reading_flag=1;//Flag: read test running
        }
        else//If the timer is running, stop it and end the read speed test; click again to restart
        {
            timer_read->stop();
            ui->textBrowser->append("Read test stopped, you can restart it!");
            is_reading_flag=0;//0 means the read test is stopped
        }
    }
}

//Handler of the write test button
void MainWindow::on_pushButton_3_clicked()
{
    if(xdma_exist_flag==0)//If XDMA was never initialised or found
    {
        ui->textBrowser->append("No XDMA device, scan or check first!");
    }
    else//XDMA already scanned and initialised
    {
        if (!timer_write->isActive())//Start the periodic write test timer if it is not active
        {
            timer_write->start(500);//Read timer period 100 ms
            ui->textBrowser->append("Starting write test......");
            is_writing_flag=1;//Flag: write test running
        }
        else//If the timer is running, stop it and end the write speed test; click again to restart
        {
            timer_write->stop();
            ui->textBrowser->append("Write test stopped, you can restart it!");
            is_writing_flag=0;//0 means the write test is stopped
        }
    }
}

//Periodically update the labels with the measured read/write speed; show 0 when there is none
void MainWindow:: refresh_display(void)
{
    QString str_rd=QString::number(rd_rate);
    QString str_wr=QString::number(wr_rate);
    if(is_reading_flag==1)ui->label_2->setText(str_rd);
    else ui->label_2->setText(0);
    if(is_writing_flag==1)ui->label_3->setText(str_wr);
    else ui->label_3->setText(0);
}

//Periodic function of the read speed test
void MainWindow::  rd_rate_get(void)
{
    rd_rate = c2h_transfer_rate(read_size);
}
//Periodic function of the write speed test
void MainWindow::  wr_rate_get(void)
{
    wr_rate = h2c_transfer_rate(write_size);
}



void MainWindow::on_pushButton_4_clicked()
{
    int buf_len=0;
    unsigned char buffer_write[1024];
    char buff[20];
    QString prinf_data;
    int offset_addr_write=0;
    if(xdma_exist_flag==0)//If XDMA was never initialised or found
    {
        ui->textBrowser->append("No XDMA device, scan or check first!");
    }
    else//XDMA already scanned and initialised
    {
         ui->textBrowser->append("Write: parsing the binary bytes in the input box...");
         QByteArray wdata=ui->textEdit->toPlainText().toLocal8Bit();
         buf_len=getHexFromText(wdata.data(),wdata.length(),buffer_write,1024);//Parse the string in the text box into the array
         if(buf_len<=0)
         {
             ui->textBrowser->append("Write error: there is no valid data to write!");
             return;
         }
         offset_addr_write=ui->lineEdit->text().toInt();//Write offset address
         sprintf(buff,"%d ",buf_len);
         prinf_data="Input data length: ";
         prinf_data+=buff;
         prinf_data+="Write address offset: ";
         sprintf(buff,"=0X%08X\r\n",offset_addr_write);
         prinf_data+=buff;
         ui->textBrowser->append(prinf_data);
         write_pack((char *)buffer_write,buf_len,offset_addr_write);//Write the data to memory
         ui->textBrowser->append("Data written!");
    }
}


void MainWindow::on_pushButton_5_clicked()
{
    unsigned char buffer_read[1024];
    QString prinf_data;
    char buff[20];
    int i=0;
    int offset_addr_read=0;
    int read_len;
    if(xdma_exist_flag==0)//If XDMA was never initialised or found
    {
        ui->textBrowser->append("No XDMA device, scan or check first!");
    }
    else//XDMA already scanned and initialised
    {
         ui->textBrowser->append("Read data");
         ui->textBrowser->append("Data read!");
         offset_addr_read=ui->lineEdit_3->text().toInt();//Read offset address
         prinf_data+="Read address offset: ";
         sprintf(buff,"0X%08X\r\n",offset_addr_read);
         prinf_data+=buff;
         prinf_data+="Read length: ";
         read_len=ui->lineEdit_4->text().toInt();
         if(read_len>1024)
         {
             ui->textBrowser->append("The read length is limited to 1024 bytes!");
             return;
         }
         sprintf(buff,"%d\r\n",read_len);
         prinf_data+=buff;

         read_pack((char *)buffer_read,read_len,offset_addr_read);//Read the given number of bytes
         for(i=0;i<read_len;i++)
         {
            sprintf(buff,"%02X",buffer_read[i]);
            prinf_data+=buff;
         }
         prinf_data+="\r\n";
         ui->textBrowser->append(prinf_data);//Print to the log window
    }
}

