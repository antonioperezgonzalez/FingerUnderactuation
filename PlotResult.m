function PlotResult(data,solution,i)

clf
axis equal
hold on
R=solution.ringPosition(:,:,i);
forcesRing=solution.forcesRing(:,:,i);
% plot point
plot(data.O(:,1),data.O(:,2),'ro')
plot(data.P(1),data.P(2),'ro')
plot(R(:,1),R(:,2),'bo')
% plot lines
PlotLine(data.O(1,:),R(1,:),'k')
PlotLine(data.O(2,:),R(1,:),'k')
PlotLine(data.O(3,:),R(2,:),'k')
PlotLine(R(1,:),R(2,:),'k')
PlotLine(R(2,:),data.P,'k')
% plot segments for excursion
u1=R(1,:)-data.O(1,:); u1=u1/norm(u1);%unit vector from O1 to ring R12
p1=data.O(1,:)+solution.x(i,1)*u1;
plot(p1(1),p1(2),'k.')
PlotLine(data.O(1,:),p1,'k')
u2=R(1,:)-data.O(2,:); u2=u2/norm(u2); %unit vector from O2 to ring R12
p2=data.O(2,:)+solution.x(i,2)*u2;
plot(p2(1),p2(2),'k.')
PlotLine(data.O(2,:),p2,'k')
u3=R(2,:)-data.O(3,:); u3=u3/norm(u3);%unit vector from O3 to ring R34
p3=data.O(3,:)+solution.x(i,3)*u3;
plot(p3(1),p3(2),'k.')
PlotLine(data.O(3,:),p3,'k')
u5=data.P-R(2,:); u5=u5/norm(u5);%unit vector from O3 to ring R34
x5=norm(solution.ringPosition(2,:,1)-data.P)-norm(data.P-R(2,:)); %excursion en 5
p5=data.P+x5*u5;
plot(p5(1),p5(2),'k.')
PlotLine(data.P,p5,'k')


% plot vector for residual forces in the rings
quiver(R(:,1),R(:,2),forcesRing(:,1),forcesRing(:,2),0)
axis(data.axis)


function PlotLine(p1,p2,Color)
dat=[p1;p2];
plot(dat(:,1),dat(:,2),Color);

