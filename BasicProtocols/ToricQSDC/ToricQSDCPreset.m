function qkdInput = ToricQSDCPreset()
% ToricQSDCPreset

qkdInput = QKDSolverInput();

%% Parameters
qkdInput.addScanParameter("depolarization", num2cell(linspace(0.01, 0.130, 50)));
qkdInput.addFixedParameter("misalignmentAngle", 0);
qkdInput.addFixedParameter("pz", 0.5);
qkdInput.addFixedParameter("fEC", 1); 

%% Modules
% 1. Using the built-in Description to guarantee perfectly formatted Kraus Operators
descriptionModule = QKDDescriptionModule(@BasicBB84Alice2DDescriptionFunc);
qkdInput.setDescriptionModule(descriptionModule);

% 2. Toric Channel
toricOptions = struct();
toricOptions.toricDistance = 3; 
toricOptions.toricThreshold = 0.109; 
toricOptions.toricScalingFactor = 0.1;
channelModule = QKDChannelModule(@ToricQSDCChannelFunc, toricOptions);
qkdInput.setChannelModule(channelModule);

% 3. Key Rate
keyRateModule = QKDKeyRateModule(@BasicKeyRateFunc);
qkdInput.setKeyRateModule(keyRateModule);

% 4. Math Solver
mathSolverOptions = struct();
mathSolverOptions.frankWolfeMethod = @FrankWolfe.vanilla;
mathSolverOptions.frankWolfeOptions = struct("maxIter", 10, "maxGap", 1e-6);
mathSolverOptions.linearConstraintTolerance = 1e-10;
mathSolverMod = QKDMathSolverModule(@FW2StepSolver, mathSolverOptions);
qkdInput.setMathSolverModule(mathSolverMod);

%% Global Options (ErrorHandling = 3 means MATLAB will throw a red error if something breaks!)
qkdInput.setGlobalOptions(struct("cvxSolver", "SDPT3", "cvxPrecision", "high", "verboseLevel", 1, "errorHandling", 3));

end