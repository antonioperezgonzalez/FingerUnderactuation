% Underactuation of three fingers, Model for solving equilibrium
% Antonio Pérez, Dec. 2022
% For a description of the model:
% https://docs.google.com/document/d/1Eq3PbS6b8wwxF9Qi_bGSTny4VEau81YJR_5l60ePdpo/edit

close all
clear all

% -----Data
data.O=[-45,75;-25,80;0,80]; % Points O1,O2,O3 (rows) in fingers MCP (origin wrist)
data.P=[-20,30]; %Point P in motor
data.axis=[-50 20 0 100];
data.L12=25; %Cable length between fingers 1 and 2 for extended position
data.L34=30; %Cable legnth between ring R12 and finger 3 for extended position
data.Fy=[0,3,0;0,1,0;0,1,0]; %Coefficients Fo,k,k2 (each row) for function force-excursion law in the fingers Fy(s)=Fo+k*s+k2*s^2
data.F5max=70; %maximum force in motor tendon
data.nPoints=10; %number of points for calculation from F5=0 to F5=F5max

% ----Initial value for unknows
x=[0,0,0,0.5,0.5]; % x(1:3) excursion for fingers 1 to 3, x(4:5)=[c12,c34] relative position of sliding rings
% ----Initial valur for variables
solution=struct;
figure
optionsFmincon=optimoptions('fmincon','Display','none');

% --- loop for each step of the simulation
deltaF5=data.F5max/data.nPoints; 
for i=1:data.nPoints
    % new value for F5
    F5(i)=data.F5max/data.nPoints*i;
    % optimization problem
    lb=[0,0,0,0.,0]; % lower bound for unknowns
    ub=[100,100,100,1,1]; % upper bound for unknowns
    fun=@(x)FunError(x,data,F5(i)); % optimization function
    
    % --- fmincon finds a solution for x
    if i>=3 %initial value fo optimization is obtaines from extrapolation
        x = interp1(solution.F5,solution.x,F5(i),'pchip');
    end
    x = fmincon(fun,x,[],[],[],[],lb,ub,[],optionsFmincon); % optimization loop to obtain the solution x
    [residual,F,ringPosition,forcesRing]=FunError(x,data,F5(i));% get results for final solution in this step
    
    % --- refine the solution in cae of high residual in equilibrium equations
   if residual>0.1
    refine % call to script to refine the solution x in case of high residual
   end

    % store the solution in structure 'solution'
    solution=storeSolution(solution,i,F5(i),x,residual,F,ringPosition,forcesRing); %store results
    
    % show results
    tab=table([1:i]',F5(1:i)',solution.x,solution.residual',solution.F,'VariableNames',{'i','F5','x','residual','F'});
    disp(tab)
    
    % plot solution in this step
    PlotResult(data,solution,i);
    pause(0.1)
    
    % stop simulation for ring too close to motor in point P
    if ringPosition(2,2)<data.P(2)+2
        disp('Simulation stopped: the ring is too close to the motor -------') 
        disp({'ring position:',ringPosition(2,2),'motor position:',data.P(2)})
        break
    end    
end

% panel with graphics of results
panelResults

% play movie with motion for the simulation
PlayMovie(data,solution,[1:size(solution.x,1)]);

% save results
if exist('results.mat','file')
   movefile('results.mat','results0.mat') 
end
save results data solution
