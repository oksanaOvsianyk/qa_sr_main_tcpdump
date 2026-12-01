#!/bin/sh
ifconfig lo up
timeout 60 tcpdump -i lo -w tcpdump_out.pcap
