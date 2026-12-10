# ECE 3300 - Lab 6: Stopwatch

## Objective

The purpose of this lab is to design and implement a digital stopwatch on the Nexys A7-100T FPGA board using Verilog.

The stopwatch displays elapsed time in MM.SS.FF format, representing minutes, seconds, and hundredths of a second.

## Design Modules

| Module | Description |
|---|---|
| timer.v | Generates a tick every 0.01 seconds. |
| stopwatch_counter.v | Counts minutes, seconds, and hundredths using BCD counters. |
| button_control.v | Uses debouncing and toggle logic to start, pause, and resume the stopwatch. |
| sseg_driver.v | Uses multiplexing to display the elapsed time. |
| top_stopwatch.v | Connects all four modules into one complete stopwatch. |

## Stopwatch Specifications

- Minutes: 00–59
- Seconds: 00–59
- Hundredths: 00–99
- Display format: MM.SS.FF
- Middle push button: Start, pause, and resume
- CPU reset button: Reset the stopwatch
- Clock frequency: 100 MHz

## Block Diagram

The following block diagram illustrates the overall stopwatch design and the connections between the timer, stopwatch counter, button control, and seven-segment display driver.

![Lab 6 - Block Diagram](https://github.com/jmasangkay/ECE3300-Lab6/blob/main/Diagram/Lab%206%20-%20Diagram.png)

## Simulation Results

All five self-checking testbenches completed with zero errors.

### 1. Timer — timer_tb.v

Verifies the timing pulses, enable signal, pause, and resume functionality.

![Timer Simulation](Simulation/Simulation_Lab6/Screenshot%202026-12-02%20220941.png)

### 2. Stopwatch Counter — stopwatch_counter_tb.v

Verifies BCD counting, seconds rollover, minutes rollover, maximum time rollover, and reset.

![Stopwatch Counter Simulation 1](Simulation/Simulation_Lab6/Screenshot%202026-12-02%20221430.png)

![Stopwatch Counter Simulation 2](Simulation/Simulation_Lab6/Screenshot%202026-12-02%20221451.png)

### 3. Button Control — button_control_tb.v

Verifies button debouncing, toggle logic, start, pause, resume, and reset functionality.

![Button Control Simulation 1](Simulation/Simulation_Lab6/Screenshot%202026-12-02%20222005.png)

![Button Control Simulation 2](Simulation/Simulation_Lab6/Screenshot%202026-12-02%20222027.png)

### 4. Seven-Segment Driver — sseg_driver_tb.v

Verifies digit selection, seven-segment decoding, multiplexing, and decimal point placement.

![Seven-Segment Driver Simulation 1](Simulation/Simulation_Lab6/Screenshot%202026-12-02%20223108.png)

![Seven-Segment Driver Simulation 2](Simulation/Simulation_Lab6/Screenshot%202026-12-02%20223142.png)

### 5. Top-Level Stopwatch — top_stopwatch_tb.v

Verifies the integration of all four modules, including counting, start, pause, resume, and reset.

![Top-Level Stopwatch Simulation 1](Simulation/Simulation_Lab6/Screenshot%202026-12-02%20223538.png)

![Top-Level Stopwatch Simulation 2](Simulation/Simulation_Lab6/Screenshot%202026-12-02%20223612.png)

## FPGA Board Demonstration

The stopwatch was implemented and tested on the Nexys A7-100T FPGA board.

[Watch Lab 6 - Stopwatch Video Demonstration](https://drive.google.com/file/d/1AcQiQdSQgJ8JX49NkChLLR5EgwNgFZCq/view?usp=drivesdk)

## Software and Hardware

- Vivado 2022.2
- Verilog HDL
- Nexys A7-100T FPGA Board

## Conclusion

The digital stopwatch was successfully designed, simulated, and implemented on the FPGA board.

All five testbenches returned zero errors. The physical board successfully demonstrated counting, start, pause, resume, and minutes rollover.

This lab demonstrates the use of BCD counters, clock division, button debouncing, toggle logic, and seven-segment display multiplexing.
