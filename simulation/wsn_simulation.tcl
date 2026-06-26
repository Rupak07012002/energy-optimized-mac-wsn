# =============================================================================
# wsn_simulation.tcl
# P112 - Energy Optimized MAC Scheme for Cluster-based WSN
# NS-2.35 Simulation Script
# Authors: Pulipati Kushank (BL.EN.U4CSE20132), Rupak N.S. (BL.EN.U4CSE20142)
# Guide  : Ms. Sreevidya B.
# =============================================================================

# ---- Simulator Setup --------------------------------------------------------
set ns [new Simulator]

puts "Starting WSN Simulation..."
puts "Modified MAC + PHY Layers Active"

# Output directory
file mkdir output

# Trace and NAM files
set tracefile [open "output/wsn_trace.tr" w]
$ns trace-all $tracefile

set namfile [open "output/wsn_animation.nam" w]
$ns namtrace-all-wireless $namfile 800 800

# ---- Simulation Parameters --------------------------------------------------
set val(chan)         Channel/WirelessChannel    ;# Channel type
set val(prop)         Propagation/TwoRayGround   ;# Propagation model
set val(netif)        Phy/WirelessPhy            ;# Physical layer (modified)
set val(mac)          Mac/802_11                 ;# MAC layer (modified)
set val(ifq)          Queue/DropTail/PriQueue    ;# Interface queue
set val(ll)           LL                         ;# Link layer
set val(ant)          Antenna/OmniAntenna        ;# Antenna
set val(ifqlen)       50                         ;# Max packet in queue
set val(nn)           20                         ;# Number of sensor nodes
set val(rp)           DSDV                       ;# Routing protocol
set val(x)            800                        ;# Topology X dimension (m)
set val(y)            800                        ;# Topology Y dimension (m)
set val(stop)         100.0                      ;# Simulation stop time (s)

puts "Number of nodes: $val(nn)"
puts "Simulation time: $val(stop)s"

# ---- Topology & Channel -----------------------------------------------------
set topo [new Topography]
$topo load_flatgrid $val(x) $val(y)

create-god $val(nn)

set chan_1_ [new $val(chan)]

# ---- Node Configuration -----------------------------------------------------
$ns node-config \
    -adhocRouting  $val(rp)    \
    -llType        $val(ll)    \
    -macType       $val(mac)   \
    -ifqType       $val(ifq)   \
    -ifqLen        $val(ifqlen)\
    -antType       $val(ant)   \
    -propType      $val(prop)  \
    -phyType       $val(netif) \
    -channel       $chan_1_    \
    -topoInstance  $topo       \
    -agentTrace    ON          \
    -routerTrace   ON          \
    -macTrace      ON          \
    -movementTrace ON

# ---- Create Nodes -----------------------------------------------------------
for {set i 0} {$i < $val(nn)} {incr i} {
    set node_($i) [$ns node]
    $node_($i) random-motion 0
}

# ---- Node Positions ---------------------------------------------------------
# Cluster-based layout: 1 cluster head (node 0) + 19 member nodes
# Cluster head at centre
$node_(0) set X_ 400.0
$node_(0) set Y_ 400.0
$node_(0) set Z_ 0.0

# Member nodes distributed around the cluster head
set positions {
    {250 250} {300 200} {350 150} {400 100} {450 150}
    {500 200} {550 250} {580 300} {580 400} {550 500}
    {500 550} {450 600} {400 650} {350 600} {300 550}
    {250 500} {200 450} {200 350} {230 300}
}

set idx 1
foreach pos $positions {
    $node_($idx) set X_ [lindex $pos 0].0
    $node_($idx) set Y_ [lindex $pos 1].0
    $node_($idx) set Z_ 0.0
    incr idx
}

# ---- Traffic Setup ----------------------------------------------------------
# Priority (Emergency) Traffic: nodes 1-4 → cluster head (node 0)
for {set i 1} {$i <= 4} {incr i} {
    set udp_($i) [new Agent/UDP]
    $ns attach-agent $node_($i) $udp_($i)

    set null_($i) [new Agent/Null]
    $ns attach-agent $node_(0) $null_($i)

    $ns connect $udp_($i) $null_($i)

    set cbr_($i) [new Application/Traffic/CBR]
    $cbr_($i) set packetSize_ 512
    $cbr_($i) set interval_   0.02   ;# 50 pkts/s — emergency/high priority
    $cbr_($i) attach-agent $udp_($i)

    $ns at 1.0  "$cbr_($i) start"
    $ns at 99.0 "$cbr_($i) stop"
}

# Standard Traffic: nodes 5-19 → cluster head (node 0)
for {set i 5} {$i < $val(nn)} {incr i} {
    set udp_($i) [new Agent/UDP]
    $ns attach-agent $node_($i) $udp_($i)

    set null_($i) [new Agent/Null]
    $ns attach-agent $node_(0) $null_($i)

    $ns connect $udp_($i) $null_($i)

    set cbr_($i) [new Application/Traffic/CBR]
    $cbr_($i) set packetSize_ 256
    $cbr_($i) set interval_   0.1    ;# 10 pkts/s — standard priority
    $cbr_($i) attach-agent $udp_($i)

    $ns at 2.0  "$cbr_($i) start"
    $ns at 99.0 "$cbr_($i) stop"
}

# ---- NAM Setup --------------------------------------------------------------
for {set i 0} {$i < $val(nn)} {incr i} {
    $ns initial_node_pos $node_($i) 20
}

# ---- Finish Procedure -------------------------------------------------------
proc finish {} {
    global ns tracefile namfile val

    $ns flush-trace
    close $tracefile
    close $namfile

    puts ""
    puts "=== Simulation Complete ==="
    puts "Trace file : output/wsn_trace.tr"
    puts "NAM file   : output/wsn_animation.nam"
    puts ""
    puts "To view animation : nam output/wsn_animation.nam"
    puts "To analyze results: cd ../scripts && ./analyze_energy.sh ../simulation/output/wsn_trace.tr"
    exit 0
}

# ---- Node Teardown ----------------------------------------------------------
for {set i 0} {$i < $val(nn)} {incr i} {
    $ns at $val(stop) "$node_($i) reset"
}

$ns at $val(stop) "finish"
$ns at [expr $val(stop) + 0.1] "puts \"Done.\"; $ns halt"

# ---- Run --------------------------------------------------------------------
puts "Running simulation..."
$ns run
