function solution=storeSolution(solution,i,F5,x,residual,F,ringPosition,forcesRing)

%store results in struct solution for step i

solution.F5(i)=F5;
solution.x(i,:)=x;
solution.residual(i)=residual;
solution.F(i,:)=F;
solution.ringPosition(:,:,i)=ringPosition;
solution.forcesRing(:,:,i)=forcesRing;