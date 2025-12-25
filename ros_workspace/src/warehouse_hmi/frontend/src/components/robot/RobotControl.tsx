import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { fetchRobotStatus } from '@/lib/api';
import { Button } from '@/components/ui/button';
import { cn } from '@/lib/utils';
import {
  Battery,
  Wifi,
  WifiOff,
  Power,
  RefreshCw,
  ArrowUp,
  ArrowDown,
  ArrowLeft,
  ArrowRight,
  Crosshair,
  AlertTriangle,
  CheckCircle,
  Clock,
} from 'lucide-react';
import { useToast } from '@/hooks/use-toast';

export const RobotControl = () => {
  const [isRestarting, setIsRestarting] = useState(false);
  const [isCalibrating, setIsCalibrating] = useState(false);
  const { toast } = useToast();

  const { data: robotStatus = { battery: 0, isOnline: false, wifiConnected: false, wifiNetwork: '', lastCalibration: '', maintenanceItems: [] } } = useQuery({
    queryKey: ['robotStatus'],
    queryFn: fetchRobotStatus
  });

  const handleRestart = () => {
    setIsRestarting(true);
    toast({
      title: 'Restarting Robot',
      description: 'Please wait 30 seconds for the system to reboot...',
    });
    setTimeout(() => {
      setIsRestarting(false);
      toast({
        title: 'Robot Online',
        description: 'System reboot completed successfully.',
      });
    }, 3000);
  };

  const handleMove = (direction: string) => {
    toast({
      title: `Moving ${direction}`,
      description: `Robot is moving ${direction.toLowerCase()}...`,
    });
  };

  const handleAutoCalibrate = () => {
    setIsCalibrating(true);
    toast({
      title: 'Calibration Started',
      description: 'Running auto-calibration sequence...',
    });
    setTimeout(() => {
      setIsCalibrating(false);
      toast({
        title: 'Calibration Complete',
        description: 'Robot calibration successful.',
      });
    }, 3000);
  };

  const batteryColor = robotStatus.battery > 50 
    ? 'text-success' 
    : robotStatus.battery > 20 
      ? 'text-warning' 
      : 'text-destructive';

  return (
    <div className="space-y-6">
      {/* Status Overview */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        {/* Battery Status */}
        <div className="bg-card border border-border rounded-xl p-6">
          <div className="flex items-center justify-between mb-4">
            <h3 className="font-semibold text-foreground">Battery Status</h3>
            <Battery className={cn('w-6 h-6', batteryColor)} />
          </div>
          <div className="relative h-4 bg-secondary rounded-full overflow-hidden mb-2">
            <div 
              className={cn(
                'absolute inset-y-0 left-0 rounded-full transition-all duration-500',
                robotStatus.battery > 50 ? 'bg-success' : 
                robotStatus.battery > 20 ? 'bg-warning' : 'bg-destructive'
              )}
              style={{ width: `${robotStatus.battery}%` }}
            />
          </div>
          <p className="text-2xl font-mono font-bold text-foreground">{robotStatus.battery}%</p>
          <p className="text-sm text-muted-foreground mt-1">
            {robotStatus.battery > 50 ? 'Healthy' : robotStatus.battery > 20 ? 'Low' : 'Critical'}
          </p>
        </div>

        {/* WiFi Status */}
        <div className="bg-card border border-border rounded-xl p-6">
          <div className="flex items-center justify-between mb-4">
            <h3 className="font-semibold text-foreground">WiFi Connection</h3>
            {robotStatus.wifiConnected ? (
              <Wifi className="w-6 h-6 text-success" />
            ) : (
              <WifiOff className="w-6 h-6 text-destructive" />
            )}
          </div>
          <p className="text-lg font-medium text-foreground">{robotStatus.wifiNetwork}</p>
          <p className="text-sm text-muted-foreground mt-1">
            {robotStatus.wifiConnected ? 'Connected' : 'Disconnected'}
          </p>
          <Button variant="outline" size="sm" className="mt-4 w-full">
            Change Network
          </Button>
        </div>

        {/* System Status */}
        <div className="bg-card border border-border rounded-xl p-6">
          <div className="flex items-center justify-between mb-4">
            <h3 className="font-semibold text-foreground">System Status</h3>
            <div className={cn(
              'w-3 h-3 rounded-full',
              robotStatus.isOnline ? 'bg-success animate-pulse' : 'bg-destructive'
            )} />
          </div>
          <p className="text-lg font-medium text-foreground">
            {robotStatus.isOnline ? 'Online' : 'Offline'}
          </p>
          <p className="text-sm text-muted-foreground mt-1">
            Last calibration: {new Date(robotStatus.lastCalibration).toLocaleDateString()}
          </p>
          <Button 
            variant="destructive" 
            size="sm" 
            className="mt-4 w-full gap-2"
            onClick={handleRestart}
            disabled={isRestarting}
          >
            {isRestarting ? (
              <RefreshCw className="w-4 h-4 animate-spin" />
            ) : (
              <Power className="w-4 h-4" />
            )}
            {isRestarting ? 'Restarting...' : 'Restart Robot'}
          </Button>
        </div>
      </div>

      {/* Calibration Controls */}
      <div className="bg-card border border-border rounded-xl p-6">
        <div className="flex items-center gap-3 mb-6">
          <div className="p-2 rounded-lg bg-primary/10">
            <Crosshair className="w-5 h-5 text-primary" />
          </div>
          <div>
            <h3 className="font-semibold text-foreground">Robot Calibration</h3>
            <p className="text-sm text-muted-foreground">Manual movement controls and calibration</p>
          </div>
        </div>

        <div className="flex flex-col md:flex-row gap-8">
          {/* Directional Controls */}
          <div className="flex-shrink-0">
            <div className="grid grid-cols-3 gap-2 w-fit">
              <div />
              <Button 
                variant="secondary" 
                size="lg" 
                className="w-16 h-16"
                onClick={() => handleMove('Forward')}
              >
                <ArrowUp className="w-8 h-8" />
              </Button>
              <div />
              
              <Button 
                variant="secondary" 
                size="lg" 
                className="w-16 h-16"
                onClick={() => handleMove('Left')}
              >
                <ArrowLeft className="w-8 h-8" />
              </Button>
              <Button 
                variant="industrial" 
                size="lg" 
                className="w-16 h-16"
                onClick={handleAutoCalibrate}
                disabled={isCalibrating}
              >
                {isCalibrating ? (
                  <RefreshCw className="w-6 h-6 animate-spin" />
                ) : (
                  <Crosshair className="w-6 h-6" />
                )}
              </Button>
              <Button 
                variant="secondary" 
                size="lg" 
                className="w-16 h-16"
                onClick={() => handleMove('Right')}
              >
                <ArrowRight className="w-8 h-8" />
              </Button>
              
              <div />
              <Button 
                variant="secondary" 
                size="lg" 
                className="w-16 h-16"
                onClick={() => handleMove('Backward')}
              >
                <ArrowDown className="w-8 h-8" />
              </Button>
              <div />
            </div>
            <p className="text-xs text-muted-foreground text-center mt-3">
              Click center button to auto-calibrate
            </p>
          </div>

          {/* ROS Script Info */}
          <div className="flex-1 bg-industrial-dark rounded-lg p-4 border border-border">
            <h4 className="font-medium text-foreground mb-3">ROS Integration</h4>
            <pre className="text-xs font-mono text-accent overflow-auto">
{`# Movement Commands
rosrun robot_control move_forward.py
rosrun robot_control move_backward.py
rosrun robot_control turn_left.py
rosrun robot_control turn_right.py

# Calibration
rosrun robot_control auto_calibrate.py

# Status Check
rostopic echo /robot/status`}
            </pre>
          </div>
        </div>
      </div>

      {/* Maintenance Checklist */}
      <div className="bg-card border border-border rounded-xl p-6">
        <div className="flex items-center gap-3 mb-6">
          <div className="p-2 rounded-lg bg-warning/10">
            <AlertTriangle className="w-5 h-5 text-warning" />
          </div>
          <div>
            <h3 className="font-semibold text-foreground">Maintenance Checklist</h3>
            <p className="text-sm text-muted-foreground">Regular maintenance items for optimal performance</p>
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {robotStatus.maintenanceItems.map((item: any) => (
            <div
              key={item.id}
              className={cn(
                'p-4 rounded-lg border',
                item.status === 'ok' && 'bg-success/5 border-success/20',
                item.status === 'warning' && 'bg-warning/5 border-warning/20',
                item.status === 'critical' && 'bg-destructive/5 border-destructive/20'
              )}
            >
              <div className="flex items-center justify-between mb-2">
                <span className="font-medium text-foreground">{item.name}</span>
                {item.status === 'ok' && <CheckCircle className="w-5 h-5 text-success" />}
                {item.status === 'warning' && <Clock className="w-5 h-5 text-warning" />}
                {item.status === 'critical' && <AlertTriangle className="w-5 h-5 text-destructive" />}
              </div>
              <div className="text-xs text-muted-foreground space-y-1">
                <p>Last checked: {item.lastChecked}</p>
                <p>Next due: {item.nextDue}</p>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};
