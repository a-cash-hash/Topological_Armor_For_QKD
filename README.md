[![DOI](https://zenodo.org/badge/402256220.svg)](https://doi.org/10.5281/zenodo.14262568)
[![MATLAB](https://img.shields.io/badge/MATLAB-Simulation-blue.svg)](https://www.mathworks.com/products/matlab.html)

# Topological Noise Suppression in BB84 (Powered by OpenQKDSecurity)

This repository contains an MTech thesis simulation framework based in MATLAB that evaluates the performance of the BB84 protocol protected by a Toric Code topological architecture. 

It is built upon the modular **OpenQKDSecurity** software package (utilizing the [Winick et al. framework](https://quantum-journal.org/papers/q-2018-07-26-77/)). By utilizing this extensible structure, this project introduces custom modules to simulate how Minimum Weight Perfect Matching (MWPM) decoders can actively suppress physical depolarization noise into manageable logical errors. Our software allows users to visualize the theoretical scalability of this "topological armor" and optimize parameters to maximize the asymptotic secure key rate in highly degraded channels.

The numerical QKD security proof is broken down into a preset and 5 different modules described below:

| Layer       | Difficulty            | Audience                                                                                                                                                             | Description                                                                                                                                                                                                                                                                                            |
|-------------|-----------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Preset      | Basic to Intermediate | Everyone                                                                                                                                                             | The Preset sets up a QKD protocol by defining parameters, options, and modules to use. This repository includes custom presets for both the baseline BB84 protocol and the Toric-armored protocol.                                                                                 |
| Description | Intermediate          | Users with intermediate knowledge of QKD protocols, including proof techniques.                                                                                      | Constructs a complete description of the protocol. Measurement observables, announcement structures, and the topological lattice geometry mapping are defined on this layer.                                                                        |
| Channel     | Intermediate          | Users with intermediate to advanced knowledge of channel simulation.                                                    | Produces expectation values from Alice and Bob's measurements on their exchanged states. In this project, it introduces raw physical depolarization noise ($p$) to test the phase transition threshold of the Toric Code.                 |
| Key Rate    | Advanced              | Users with advanced knowledgeable of numerical proof techniques in QKD.                                                                                              | Determines the key rate of the protocols based on the given parameters. Calculates the Error Correction Leakage to account for the classical information penalty during public reconciliation. |
| Math Solver | Advanced              | Users with advanced knowledge of convex optimization.                                                                                                                | Calculates a strict lower bound on the quantum relative entropy between the key and Eve ($D_{\min}$) via convex optimization, identifying the worst-case scenario.                                                                                                                                                                                       |
| Optimizer   | Advanced              | Users with knowledge of general optimization techniques. | Routines to perform unstructured optimization on selected parameters, using the key rate as the objective.                                                              |

Once parameters and options are packaged into a preset file, running a comparative simulation is highly streamlined:

```matlab
% Set up the presets for both the baseline protocol and the armored protocol
qkdInputBasic = BasicBB84Alice2DPreset();
qkdInputToric = ToricQSDCPreset();

% Run the QKDSolver with these inputs
resultsBasic = MainIteration(qkdInputBasic);
resultsToric = MainIteration(qkdInputToric);

% Save the data
save("BasicBB84Alice2DResults.mat","resultsBasic","qkdInputBasic");
save("ToricQSDCResults.mat","resultsToric","qkdInputToric");

% Generate comparative plots of key rates for BB84 and toric codes in a single graph
run cmpkeyrates.m
