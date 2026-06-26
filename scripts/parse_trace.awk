#!/usr/bin/awk -f
# =============================================================================
# parse_trace.awk
# P112 – NS-2 Trace File Parser
# Extracts: PDR, Delay, Packet counts from NS-2 wireless trace
#
# Usage:
#   awk -f parse_trace.awk ../simulation/output/wsn_trace.tr
# =============================================================================

BEGIN {
    sent     = 0
    received = 0
    dropped  = 0
    total_delay = 0.0
    delay_count = 0

    print "=== P112 WSN Simulation Analysis ==="
    print ""
}

# NS-2 wireless trace format:
# <event> <time> <node_id> <layer> <flags> <seq_no> <pkt_type> <pkt_size> ...
# Event types: s=send, r=receive, d=drop, f=forward

# Count sent packets at MAC layer
/^s/ && /MAC/ {
    sent++
    send_time[$5] = $2   # store send time keyed by seq no
}

# Count received packets at MAC layer
/^r/ && /MAC/ {
    received++
    if ($5 in send_time) {
        delay = $2 - send_time[$5]
        if (delay > 0) {
            total_delay += delay
            delay_count++
        }
    }
}

# Count dropped packets
/^d/ {
    dropped++
}

END {
    if (sent > 0) {
        pdr = (received / sent) * 100.0
    } else {
        pdr = 0.0
    }

    if (delay_count > 0) {
        avg_delay = total_delay / delay_count
    } else {
        avg_delay = 0.0
    }

    printf "Total Packets Sent     : %d\n", sent
    printf "Total Packets Received : %d\n", received
    printf "Total Packets Dropped  : %d\n", dropped
    printf "Packet Delivery Ratio  : %.2f%%\n", pdr
    printf "Average Delay          : %.6f s\n", avg_delay
    printf "\n"
    printf "Throughput Estimate    : %.2f pkts/s\n", received / 100.0
    print  ""
    print  "Note: Run plot_results.py for graphical analysis."
}
