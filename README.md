[![DOI](https://zenodo.org/badge/402256220.svg)](https://doi.org/10.5281/zenodo.14262568)
[![MATLAB](https://img.shields.io/badge/MATLAB-Simulation-blue.svg)](https://www.mathworks.com/products/matlab.html)

# Topological Noise Suppression in Quantum Key Distribution
**Master of Technology (MTech) Thesis Repository**

This repository contains the numerical simulation framework, mathematical solvers, and core codebase for the MTech thesis investigating the integration of Toric Code topological error correction with the standard BB84 Quantum Key Distribution (QKD) protocol. 

The full theoretical framework, rigorous mathematical proofs, and topological lattice definitions are documented in the accompanying manuscript: `Thesis.pdf`.

## 📄 Abstract
While theoretical QKD protocols like BB84 offer unconditional security, practical implementations over fiber-optic channels are highly vulnerable to physical depolarization noise. High error rates during the quantum transmission phase inevitably lead to catastrophic information leakage during classical reconciliation, forcing the protocol to abort. 

This research bridges quantum error correction and quantum cryptography. By mapping the transmitted qubits onto a 3D torus utilizing a Toric Code architecture and decoding the syndromes via Minimum Weight Perfect Matching (MWPM), this project demonstrates active suppression of physical noise. The codebase leverages Semidefinite Programming (SDP) to calculate the absolute minimum privacy bounds, ultimately extracting the maximum asymptotic secure key rate over severely degraded channels.

## 🔬 Methodology & Core Contributions
* **Topological Error Suppression:** Implementation of a Toric Code MWPM decoder to map raw physical depolarization ($p$) to a suppressed logical error rate ($p_L$).
* **Numerical Security Proofs:** Calculation of the worst-case quantum relative entropy ($D_{\min}$) between the established key and an eavesdropper using Frank-Wolfe optimization algorithms.
* **Leakage Penalty Modeling:** Precise modeling of Error Correction Leakage ($\Delta_{EC}$) during the public sifting and reconciliation phases.
* **Comparative Visualization:** Direct analytical modeling comparing the phase transition thresholds of armored versus unarmored qubits, outputting the basic BB84 and toric code key rates directly into one single graph.

---

## 🏗️ Software Architecture (OpenQKDSecurity Extension)

This simulation environment extends the **OpenQKDSecurity** package (utilizing the [Winick et al. framework](https://quantum-journal.org/papers/q-2018-07-26-77/)). The numerical QKD security proof is modularized into distinct layers to separate the physical quantum channel simulations from the convex optimization solvers:

| Layer       | Thesis Implementation Focus                                                                                                                                                             |
|-------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Preset**      | Defines protocol parameters and bounds. Includes custom presets for both the baseline protocol (`BasicBB84Alice2DPreset`) and the armored protocol (`ToricQSDCPreset`).                                                                                 |
| **Description** | Constructs the quantum protocol's state space. Defines measurement observables, announcement structures, and maps the physical qubits to the topological lattice geometry.                                                                        |
| **Channel**     | Produces expectation values from Alice and Bob's measurements. In this framework, it introduces raw physical depolarization noise to stress-test the error correction thresholds.                 |
| **Key Rate**    | Calculates the classical information penalty of the public reconciliation channel and prepares the matrix structures for the dual-step solver. |
| **Math Solver** | Executes the Semidefinite Programming (SDP) routines to compute a strict lower bound on the quantum relative entropy, yielding the final guaranteed privacy bound.                                                                                                                                                                                       |

---

## 🚀 Installation & Dependencies

The software requires **MATLAB 2020b or newer**. The environment relies on the following external dependencies for matrix optimization and quantum channel operations:

1. **[CVX](https://github.com/cvxr/CVX) (v2.2.2):** A library for solving convex optimization problems in MATLAB. 
2. **[QETLAB](https://github.com/nathanieljohnston/QETLAB) (v1.0):** A MATLAB toolbox for operations involving quantum channels and entanglement.

### Setup Instructions
1. Clone this repository or download and extract the ZIP file.
2. Install CVX and QETLAB according to their respective documentation.
3. Open MATLAB. Right-click the root thesis repository folder and select **"Add to Path > Selected folder and Subfolders"**. Ensure QETLAB and CVX are also added to your path.
4. Run `testInstall.m` in the MATLAB command window to verify solver configurations.

---

## 📊 Execution & Reproducibility

To reproduce the findings presented in the thesis, execute the modules from the MATLAB command window. Pre-compiled expectation values are provided in the `.mat` files for rapid visualization.

**1. Simulate the Baseline BB84 Protocol**
Calculates the performance and degradation of standard, unarmored qubits.
```matlab
run BasicProtocols/BasicBB84Alice2D/mainBasicBB84Alice2D.m
```

**2. Simulate the Toric Code Protected Protocol**
Applies the MWPM decoder logic and calculates the suppressed logical error thresholds.
```matlab
run BasicProtocols/ToricQSDC/mainToricQSDC.m
```

**3. Generate Thesis Visualizations**
To analyze the exact performance impact of the topological armor, run the comparative script. This generates a plot displaying the key rates of both basic BB84 and the toric code combined into one single graph for direct analytical comparison.
```matlab
run cmpkeyrates.m
```

---

## 🎓 Academic Information & Citing
* **Degree:** Master of Technology (MTech)
* **Institution:** Indian Institute of Engineering Science and Technology (IIEST), Shibpur
* **Author:** Akash Sarkar
* **Mentor:** Prof.Abhik Mukherjee

If utilizing this specific topological framework, visualization data, or MWPM integration in academic research, please cite the included `Thesis.pdf`. 

To cite the foundational OpenQKDSecurity optimization solvers, use:
```bib
@software{burniston_2024_14262569,
  author       = {Burniston, John and Wang, Wenyuan and others},
  title        = {Open {QKD} {S}ecurity: {V}ersion 2.1.0},
  year         = 2024,
  publisher    = {Zenodo},
  doi          = {10.5281/zenodo.14262569},
}
```
