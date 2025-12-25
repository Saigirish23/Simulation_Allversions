import { DashboardLayout } from '@/components/layout/DashboardLayout';
import { RobotControl } from '@/components/robot/RobotControl';

const Robot = () => {
  return (
    <DashboardLayout title="Robot Control" subtitle="Monitor and control warehouse robot operations">
      <RobotControl />
    </DashboardLayout>
  );
};

export default Robot;
