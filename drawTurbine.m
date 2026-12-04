% Turbine Model Program
%
% Plot 2-D image of Turbine control volume and Data Graph
%
% Icons: Pressure, Temp., Velocity, mass flow rate, Heat Loss, Shaft Power.

function drawTurbine(ax)
cla(ax);
hold(ax,'on');

xlim(ax,[0 12]);
ylim(ax,[0 7]);
axis(ax,'equal');
axis(ax,'off');

% Turbine casing
patch(ax,[3 8 8 3], ...
    [2 1 6 5], ...
    [0.65 0.76 0.86], ...
    'EdgeColor',[0.2 0.3 0.4], ...
    'LineWidth',2);

% Inlet pipe
plot(ax,[0.5 3],[3.5 3.5], ...
    'Color',[0.15 0.45 0.85], ...
    'LineWidth',6);

% Outlet pipe
plot(ax,[8 11],[3.5 3.5], ...
    'Color',[0.85 0.45 0.15], ...
    'LineWidth',6);

% Flow direction arrows
quiver(ax,1,3.5,1,0,0, ...
    'Color',[1 1 1], ...
    'LineWidth',2);

quiver(ax,9,3.5,1,0,0, ...
    'Color',[1 1 1], ...
    'LineWidth',2);

% State markers
plot(ax,1.2,3.5,'bo', ...
    'MarkerFaceColor','b');

plot(ax,10,3.5,'ro', ...
    'MarkerFaceColor','r');

% Labels
text(ax,0.3,4.3,'STATE 1 - INLET', ...
    'FontWeight','bold');

text(ax,8,4.3,'STATE 2 - OUTLET', ...
    'FontWeight','bold');

text(ax,4.3,6.5,'SSSF TURBINE', ...
    'FontWeight','bold','FontSize',12);

text(ax,4.3,0.5,'Shaft Work Output', ...
    'FontWeight','bold');

hold(ax,'off');
end
