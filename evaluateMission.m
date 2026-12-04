
function mission = evaluateMission(id,inputs,results, ...
    targetPower,minQuality,maxFlow,baseline)
% EVALUATEMISSION Evaluate one of four missions.
%
% targetPower: target or minimum power in kW
% minQuality: minimum outlet quality in %
% maxFlow:    maximum mass flow rate in kg/s
% baseline:   structure with .inputs and .results

mission.completed = false;
mission.title = '';
mission.message = '';
mission.score = NaN;

validation = validateTurbine(inputs,results);

if ~validation.passed
    mission.message = ...
        'Simulation failed engineering validation.';
    return;
end

switch id

    case 1
        mission.title = 'Power Target';

        if targetPower <= 0
            error('Target power must be positive.');
        end

        deviation = ...
            abs(results.power-targetPower)/targetPower;

        mission.score = 100*deviation;

        mission.completed = deviation <= 0.05;

        mission.message = sprintf( ...
            ['Target: %.2f kW\n' ...
            'Actual: %.2f kW\n' ...
            'Deviation: %.2f%%\n' ...
            'Allowed deviation: 5%%'], ...
            targetPower,results.power,100*deviation);

    case 2
        mission.title = 'Protect the Turbine';

        if ~strcmp(inputs.fluid,'Water/Steam')
            mission.message = ...
                'This mission requires Water/Steam.';
            return;
        end

        if ~isfinite(results.outlet.x)
            mission.message = ...
                ['Outlet must be in the saturated ' ...
                'liquid-vapor region.'];
            return;
        end

        actualQuality = 100*results.outlet.x;

        enoughPower = results.power >= targetPower;
        enoughQuality = actualQuality >= minQuality;

        mission.completed = ...
            enoughPower && enoughQuality;

        mission.score = actualQuality;

        mission.message = sprintf( ...
            ['Required power: %.2f kW\n' ...
            'Actual power: %.2f kW\n' ...
            'Minimum quality: %.2f%%\n' ...
            'Actual quality: %.2f%%'], ...
            targetPower,results.power, ...
            minQuality,actualQuality);

    case 3
        mission.title = 'Efficient Operation';

        enoughPower = results.power >= targetPower;
        flowValid = inputs.mdot <= maxFlow;
        etaValid = inputs.eta >= 0.80;

        mission.completed = enoughPower && ...
            flowValid && etaValid;

        mission.score = 100*inputs.eta;

        mission.message = sprintf( ...
            ['Required power: %.2f kW\n' ...
            'Actual power: %.2f kW\n' ...
            'Max flow: %.2f kg/s\n' ...
            'Actual flow: %.2f kg/s\n' ...
            'Efficiency: %.2f%% (minimum 80%%)'], ...
            targetPower,results.power, ...
            maxFlow,inputs.mdot,100*inputs.eta);


    case 4

        mission.title = 'Fluid Research';

        % Require an existing baseline.
        if isempty(baseline) || ...
                ~isfield(baseline,'inputs') || ...
                ~isfield(baseline,'results')

            mission.message = ...
                'Save a baseline working fluid first.';
            return;
        end

        % Require a different working fluid.
        if strcmp(baseline.inputs.fluid,inputs.fluid)

            mission.message = ...
                'Select a different working fluid.';
            return;
        end

        % Verify that the baseline was valid.
        oldValidation = validateTurbine( ...
            baseline.inputs,baseline.results);

        if ~oldValidation.passed
            mission.message = ...
                'The saved baseline failed validation.';
            return;
        end

        oldWork = baseline.results.specificWork;
        newWork = results.specificWork;

        % Compare specific work, not absolute enthalpy.
        difference = newWork-oldWork;

        percentDifference = ...
            100*difference/abs(oldWork);

        % Require at least a 5% performance difference
        % that the player can investigate.
        mission.completed = ...
            abs(percentDifference) >= 5;

        mission.score = abs(percentDifference);

        mission.message = sprintf( ...
            ['Baseline Fluid: %s\n' ...
            'Baseline Specific Work: %.2f kJ/kg\n\n' ...
            'Current Fluid: %s\n' ...
            'Current Specific Work: %.2f kJ/kg\n\n' ...
            'Difference: %.2f kJ/kg\n' ...
            'Relative Difference: %.2f%%\n\n' ...
            'Mission requirement: at least 5%% difference.'], ...
            baseline.inputs.fluid,oldWork, ...
            inputs.fluid,newWork, ...
            difference,percentDifference);


        otherwise
        error('Unknown mission number.');
    end

if mission.completed
    mission.message = sprintf( ...
        'MISSION COMPLETE!\n\n%s',mission.message);
else
    mission.message = sprintf( ...
        'MISSION NOT YET COMPLETE\n\n%s',mission.message);
end

end
