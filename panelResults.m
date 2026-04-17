% panel of results
figure
hold on
subplot(4,1,1)
plot(solution.residual,'.-')
title('residual');
ylim([0,10]);
subplot(4,1,2)
plot(solution.x(:,1:3),'.-')
title('excursion');
subplot(4,1,3)
plot(solution.x(:,4:5),'.-')
title('c');
subplot(4,1,4)
plot(solution.F,'.-')
title('forces');
xlabel('Force F5')