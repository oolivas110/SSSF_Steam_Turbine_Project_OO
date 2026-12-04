
function investigation = runInvestigations(inputs,kind)
% RUNINVESTIGATIONS Perform a parameter sweep.
%
% kind:
% 1 = Inlet pressure
% 2 = Inlet temperature
% 3 = Outlet pressure
% 4 = Isentropic efficiency
% 5 = Mass flow rate

    checkTurbineInputs(inputs);

    N = 25;

    switch kind

        case 1
            name = 'Inlet Pressure vs Shaft Power';
            field = 'P1';
            units = 'Inlet Pressure (MPa)';

            low = max(inputs.P2*1.1,inputs.P1*0.6);
            high = min(20,inputs.P1*1.4);

        case 2
            name = 'Inlet Temperature vs Shaft Power';
            field = 'T1';
            units = 'Inlet Temperature (C)';

            low = max(-50,inputs.T1-80);
            high = min(650,inputs.T1+80);

        case 3
            name = 'Outlet Pressure vs Shaft Power';
            field = 'P2';
            units = 'Outlet Pressure (MPa)';

            low = max(0.001,inputs.P2*0.5);
            high = min(inputs.P1*0.95,inputs.P2*2);

        case 4
            name = 'Efficiency vs Shaft Power';
            field = 'eta';
            units = 'Isentropic Efficiency (%)';

            low = 0.5;
            high = 1;

        case 5
            name = 'Mass Flow Rate vs Shaft Power';
            field = 'mdot';
            units = 'Mass Flow Rate (kg/s)';

            low = max(0.1,inputs.mdot*0.25);
            high = min(100,inputs.mdot*2);

        otherwise
            error('Invalid investigation number.');
    end

    if low >= high
        error('Investigation range is invalid.');
    end

    x = linspace(low,high,N);

    power = NaN(1,N);
    specificWork = NaN(1,N);
    quality = NaN(1,N);
    outletTemp = NaN(1,N);

    % Change one independent variable at a time.
    for i = 1:N
        test = inputs;
        test.(field) = x(i);

        try
            r = turbineModel(test);

            power(i) = r.power;
            specificWork(i) = r.specificWork;
            quality(i) = r.outlet.x;
            outletTemp(i) = r.outlet.T;

        catch
            % Invalid operating points are excluded.
            % Do not replace them with false zero-power data.
        end
    end

    % Convert efficiency x-axis to percentage.
    if kind == 4
        x = x*100;
    end

    if nnz(isfinite(power)) < 3
        error(['Fewer than three valid operating points. ' ...
               'Choose another baseline condition.']);
    end

    investigation.name = name;
    investigation.kind = kind;
    investigation.xLabel = units;
    investigation.x = x;
    investigation.power = power;
    investigation.specificWork = specificWork;
    investigation.quality = quality;
    investigation.outletTemperature = outletTemp;
    investigation.validCount = nnz(isfinite(power));
    investigation.totalCount = N;

    % Baseline operating point
    baseline = turbineModel(inputs);

    investigation.baselinePower = baseline.power;

    switch kind
        case 1
            investigation.baselineX = inputs.P1;
        case 2
            investigation.baselineX = inputs.T1;
        case 3
            investigation.baselineX = inputs.P2;
        case 4
            investigation.baselineX = inputs.eta*100;
        case 5
            investigation.baselineX = inputs.mdot;
    end

end
