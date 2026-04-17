% finds a refined solution for points with high residual after minimization
% with fmincon

disp(['start refining the solution for this step:',num2str(i),'--->'])


%% --------use genetic algorithm for reducing residual
    delta=0.2; %factor for range in ga search
    nn=0; %times of repeated aplication of ga 
    bestresidual=residual;
    xbestresidual=x;
    % creates and show table of evolution
    tableIter=table(i,nn,residual,bestresidual,xbestresidual,'VariableNames',{'i','iter','residual','bestresidual','xbestresidual'});
    disp(tableIter)
    while and(nn<10,residual>0.1) %repeat nn times if residual >0.1
        nn=nn+1;
        % aplication of GA
        options = optimoptions('ga','PopulationSize',1000,'Display','none');%,'PlotFcn',@gaplotbestf); %'PlotFcn',@gaplotbestf,;
        lb=x-delta*[1 1 1 0.1 0.1];
        ub=x+delta*[1 1 1 0.1 0.1];
        x = ga(fun,numel(x),[],[],[],[],lb,ub,[],options); %optimization loop with genetic algorithm ga
        % get results for final solution after this step
        [residual,F,ringPosition,forcesRing]=FunError(x,data,F5(i));
        % strategy depending on the new residual
        if residual<bestresidual % updates the new center point for aplication of ga
            bestresidual=residual;
            xbestresidual=x;
        else
            x=xbestresidual; %keeps the previous center point
        end
        % show table of evolution
        tableIter(end+1,:)=table(i,nn,residual,bestresidual,xbestresidual);
        disp(tableIter)
    end
    x=xbestresidual; %final solution x
    if nn>0
        [residual,F,ringPosition,forcesRing]=FunError(x,data,F5(i));% get results for final solution in this step
    end


%% ----------- Other ideas (no used)
%% Initial idea
if 0
xbadCorrec=[];
%select points with good and bad solution (low residual)
igood=find(solution.residual<0.1);
xgood=solution.x(igood,:);
ibad=find(solution.residual>=0.1);
ibadextrap=find(ibad>igood(end));
ibadinterp=find(ibad<igood(end))
figure,plot(igood,xgood,'-o')
xbadCorrecInterp=interp1(igood,xgood,ibad(ibadinterp),'linear')
xbadCorrecExtrap=interp1(igood,xgood,ibad(ibadextrap),'method','extrap')
xbadCorrec(ibadinterp,:)=xbadCorrecInterp;
xbadCorrec(ibadextrap,:)=xbadCorrecExtrap;
pause

options = optimoptions('ga','PopulationSize',1000,'PlotFcn',@gaplotbestf) %'PlotFcn',@gaplotbestf

for i=1:numel(ibad)
    i
    hold on
    plot(ibad,xbadCorrec,'-or')
    lb=xbadCorrec(i,:)+[-2 -2 -2 -0.1 -0.1];%%ga
    ub=xbadCorrec(i,:)+[2 2 2 0.1 0.1];%%ga
    fun=@(x)FunError(x,data,F5(ibad(i))); % optimization function
    xiNew = ga(fun,size(solution.x,2),[],[],[],[],lb,ub,[],options); % optimization loop with genetic algorithm ga 
    % xiNew = fmincon(fun,xbadCorrec(i,:),[],[],[],[],lb,ub,[]) %optimization with fmincon
    % xiNew=xbadCorrec(i,:); %direct value from interpolation
    [residual,F,ringPosition,forcesRing]=FunError(xiNew,data,ibad(i));
    solution=storeSolution(solution,ibad(i),F5(ibad(i)),xiNew,residual,F,ringPosition,forcesRing); %store results
    pause
end


end

%% optimize from the new points
if 0
options = optimoptions('ga','PopulationSize',1000,'PlotFcn',@gaplotbestf) %'PlotFcn',@gaplotbestf
for i=2:size(solution.x,1)-1
    if solution.residual(i)>0.1
        ii=[1:i-1,i+1:size(solution.x,1)];
        xsol=solution.x(ii,:);
        xiNew=interp1(ii,xsol,i);
        lb=min([solution.x(i-1,:);solution.x(i+1,:)])+[-1 -1 -1 -0.1 -0.1];
        ub=max([solution.x(i-1,:);solution.x(i+1,:)])+[1 1 1 0.1 0.1];
        x = ga(fun,size(solution.x,2),[],[],[],[],lb,ub,[],options); % optimization loop with genetic algorithm ga 
        [residual,F,ringPosition,forcesRing]=FunError(x,data,F5(i)); % get solution results 
        solution=storeSolution(solution,i,F5(i),x,residual,F,ringPosition,forcesRing); %store results
        pause
    end
end
end

%%
if 0
% find new solution for points with high residual starting from an interpolated solution
for i=2:size(solution.x,1)-1
    if solution.residual(i)>0.1
        ii=[1:i-1,i+1:size(solution.x,1)]
        xsol=solution.x(ii,:)
        xiNew=interp1(ii,xsol,i,'cubic') %interpolate
        [residual,F,ringPosition,forcesRing]=FunError(xiNew,data,F5(i));% get solution results
        solution=storeSolution(solution,i,F5(i),xiNew,residual,F,ringPosition,forcesRing); %store results
        pause
    end
end
end


%% ------ reduce F5 increment (underelaxation)
if 0
    n=2;
    while and(residual>0.1,n<32)
    partialDelta=deltaF5/n;
    %optionsFminconi=optimoptions('fmincon','Display','iter');
    xi=x;
        for j=1:n
            n,j
            F5i=F5(i-1)+j*partialDelta;
            funi=@(xi)FunError(xi,data,F5i); % optimization function
            %         if j==1
            %          xi=interp1(solution.F5,solution.x,F5i,'pchip');
            %         else
            %          xi=interp1([solution.F5 F5i0],[solution.x;xi],F5i,'pchip')
            %         end
            xi = fmincon(funi,xi,[],[],[],[],lb,ub,[],optionsFmincon); % optimization loop for partial delta
            [residuali]=FunError(xi,data,F5i)% get results for final solution in this partial step
            if and(n<32,residuali>0.1)
                n=n*2;
                break
            end
            %F5i0=F5i;
        end
        if j==n
            x=xi;
            [residual,F,ringPosition,forcesRing]=FunError(x,data,F5(i));% get results for final solution in this step
        end
    end
end
%end

