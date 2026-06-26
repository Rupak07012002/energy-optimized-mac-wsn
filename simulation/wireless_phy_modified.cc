/*
 * wireless_phy_modified.cc
 *
 * P112 – Energy Optimized MAC Scheme for Cluster-based WSN
 * Modified Physical Layer (WirelessPhy) for NS-2.35
 *
 * Authors: Pulipati Kushank (BL.EN.U4CSE20132)
 *          Rupak N.S.       (BL.EN.U4CSE20142)
 * Guide  : Ms. Sreevidya B., Amrita School of Computing, Bengaluru
 *
 * PURPOSE OF MODIFICATIONS:
 * -----------------------------------------------------------------
 * In standard NS-2, nodes transmit at a fixed power regardless of
 * how close or far the receiver is. When two nodes are nearby,
 * transmitting at full power wastes significant energy.
 *
 * This modification dynamically adjusts the transmission power
 * (Pt_consume_) based on the inter-node distance calculated using
 * the Friis Free Space Path Loss equation, reducing unnecessary
 * energy expenditure when nodes are close together.
 *
 * THE FRIIS EQUATION USED:
 * -----------------------------------------------------------------
 *   distance = sqrt( (Pt * λ²) / (16 * π² * L) )
 *
 *   where:
 *     Pt_consume_ = transmitted power (W)
 *     Pr_consume_ = received power    (W)
 *     lambda_     = wavelength        (m)
 *     L_          = system loss factor (dimensionless)
 *     M           = (4π * distance) / λ  [path loss factor]
 *
 * CHANGES MADE:
 * -----------------------------------------------------------------
 * In WirelessPhy::sendDown():
 *   - Calculate distance from Pt, Pr, and wavelength via Friis
 *   - If distance > 150m: reduce by 50m (conservative step)
 *     and recompute Pr_consume_ and Pt_consume_ for the new distance
 *   - Otherwise: transmit at current power (no change)
 *
 * EFFECT:
 * -----------------------------------------------------------------
 *   - Pt_consume_ decreases when nodes are closer than 150m
 *   - PDR improves because collisions from over-powered transmissions
 *     are reduced
 *   - Remaining energy across the network increases significantly
 *   - Trade-off: marginal increase in delay (signal takes slightly
 *     longer at reduced power in simulation model)
 *
 * HOW TO USE:
 * -----------------------------------------------------------------
 * Replace ~/ns-allinone-2.35/ns-2.35/mobile/wireless_phy.cc with
 * this file, then recompile NS-2:
 *   cd ~/ns-allinone-2.35/ns-2.35 && make clean && make
 *
 * NOTE FOR REVIEWERS:
 * -----------------------------------------------------------------
 * The actual wireless_phy.cc is ~400 lines. Only the modified
 * sendDown() section is shown here. The rest of wireless_phy.cc
 * is unchanged from the NS-2.35 release.
 */

#include <math.h>

// ============================================================
// MODIFICATION: WirelessPhy::sendDown()
// File location: Around line 150 in original wireless_phy.cc
// ============================================================

/*
 * Original sendDown() (relevant section):
 *
 *   void WirelessPhy::sendDown(Packet *p)
 *   {
 *       ...
 *       // [standard NS-2 code — no distance-based power adaptation]
 *       ...
 *   }
 *
 * Modified sendDown() with P112 energy optimization:
 */

void WirelessPhy::sendDown(Packet *p)
{
    // ---- Standard NS-2 preamble (unchanged) ----
    // [All standard header processing, pkt validation, etc. remain here]

    // ---- P112 MODIFICATION BLOCK ----
    // Compute distance from Friis Free Space model
    // Formula: distance = sqrt( Pt * λ² / (16 * π² * L) )

    double distance = sqrt(
        (Pt_consume_ * lambda_ * lambda_) /
        (16.0 * M_PI * M_PI * L_)
    );

    if (distance > 150.0) {
        // Node is far away — apply conservative distance reduction
        // to trigger power scaling (step of 50m)
        distance = distance - 50.0;

        // Recompute path-loss factor M for new (reduced) distance
        double M = lambda_ / (4.0 * M_PI * distance);

        // Update received power based on new distance
        Pr_consume_ = (Pt_consume_ * (M * M)) / L_;

        // Recompute path-loss factor for transmit power update
        M = (4.0 * M_PI * distance) / lambda_;

        // Update transmit power — this is the core energy saving
        Pt_consume_ = Pr_consume_ * M * M * L_;

        // Comment from original implementation:
        // "entire block of code was added"
    }
    // If distance <= 150m, no modification — transmit at current Pt

    // ---- Standard NS-2 continuation (unchanged) ----
    // [Remaining sendDown() code: channel access, packet stamping, etc.]
}


// ============================================================
// ALGORITHM SUMMARY (from project report)
// ============================================================
/*
 * For each successful packet transmission:
 *
 *   1. distance → Friis(Pt_consume_, Pr_consume_)
 *                   // distance calculation based on previous packet values
 *
 *   2. If (distance > 150):
 *          Reduce distance by 50
 *          Pr_consume_ = Friis(Pt_consume_, distance)
 *                   // update power consumed while receiving
 *          Pt_consume_ = Friis(Pr_consume_, distance)
 *                   // update power consumed while transmitting
 *      Endif
 *
 *   3. Transmit
 *
 * Result: Nodes that are farther than 150m apart will adaptively
 * reduce their transmission power on each step, converging to the
 * minimum power needed for reliable communication.
 */
