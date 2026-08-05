function [newParams, modParser] = ToricQSDCChannelFunc(params, options, debugInfo)
% ToricQSDCChannelFunc: Intercepts physical noise and applies Toric logical scaling.

arguments
    params (1,1) struct
    options (1,1) struct
    debugInfo (1,1) DebugInfo
end

%% Options Parser
optionsParser = makeGlobalOptionsParser(mfilename);
optionsParser.addOptionalParam("toricDistance", 3, @(x) mustBePositive(x));
optionsParser.addOptionalParam("toricThreshold", 0.109, @(x) mustBePositive(x));
optionsParser.addOptionalParam("toricScalingFactor", 0.1, @(x) mustBePositive(x));
optionsParser.addOptionalParam("useToric", true, @islogical);

optionsParser.parse(options);
options = optionsParser.Results;

%% Module Parser
modParser = moduleParser(mfilename);
modParser.addRequiredParam("observablesJoint", @(x) allCells(x,@ishermitian));
modParser.addRequiredParam("dimA", @isscalar, @(x) x==2); 
modParser.addRequiredParam("dimB", @isscalar, @(x) x==2); 
modParser.addOptionalParam("depolarization", 0, @isscalar, @(x) mustBeInRange(x,0,1));
modParser.addOptionalParam("misalignmentAngle", 0, @isscalar, @mustBeReal);
modParser.addAdditionalConstraint(@observablesAndDimensionsMustBeTheSame, ["observablesJoint","dimA","dimB"]);
modParser.parse(params);
params = modParser.Results;

%% Toric Code Logical Error Calculation
physicalError = params.depolarization;
d = options.toricDistance;
p_th = options.toricThreshold;
c = options.toricScalingFactor;

% Check our new boolean flag!
if options.useToric
    % Run the Toric Armor Formula
    if physicalError < p_th
        logicalErrorRate = c * (physicalError / p_th)^((d + 1) / 2);
    else
        logicalErrorRate = 1.0; 
    end
else
    % Basic BB84 (No Armor): The noise hits the message directly!
    logicalErrorRate = physicalError; 
end

logicalErrorRate = min(max(logicalErrorRate, 0), 1.0);

%% Quantum State Setup (Identical to Basic BB84 2D to guarantee solver compatibility)
newParams = struct();
dimA = params.dimA;
dimB = params.dimB;

rhoAB = MaxEntangled(dimA, false, false); 
rhoAB = (rhoAB * rhoAB') / dimA;

%% Apply the LOGICAL Error to the State
depolChoiMat = Qudit.depolarizationChoiMat(dimB, logicalErrorRate);
rhoAB = PartialMap(rhoAB, depolChoiMat, 2, [dimA, dimB]);

rotationKrausOps = {Qudit.rotateStateZXY(params.misalignmentAngle, [0,0,1], "angleOnBlochSphere", false)};
rhoAB = PartialMap(rhoAB, rotationKrausOps, 2, [dimA, dimB]);

%% Generate Expectation Values
expectationsJoint = zeros(size(params.observablesJoint));
for index = 1:numel(params.observablesJoint)
    expectationsJoint(index) = real(trace(params.observablesJoint{index} * rhoAB));
end
newParams.expectationsJoint = expectationsJoint;

end