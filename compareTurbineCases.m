
function comparison = compareTurbineCases(caseA,caseB)
% COMPARETURBINECASES Compare two operating points.

A = turbineModel(caseA);
B = turbineModel(caseB);

comparison.A = A;
comparison.B = B;

comparison.powerDifference = B.power-A.power;

comparison.percentPowerChange = ...
    100*(B.power-A.power)/A.power;

% Only compare absolute outlet enthalpies
% when both cases use the same working fluid.
if strcmp(caseA.fluid,caseB.fluid)
    comparison.enthalpyDifference = ...
        B.outlet.h-A.outlet.h;
else
    comparison.enthalpyDifference = NaN;
end

comparison.temperatureDifference = ...
    B.outlet.T-A.outlet.T;

comparison.specificWorkDifference = ...
    B.specificWork-A.specificWork;

% Steam quality is not meaningful in every phase.
if isfinite(A.outlet.x) && isfinite(B.outlet.x)
    comparison.qualityDifference = ...
        100*(B.outlet.x-A.outlet.x);
else
    comparison.qualityDifference = NaN;
end

comparison.validationA = validateTurbine(caseA,A);
comparison.validationB = validateTurbine(caseB,B);

end
