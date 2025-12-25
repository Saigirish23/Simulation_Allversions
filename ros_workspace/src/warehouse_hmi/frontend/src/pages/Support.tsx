import { DashboardLayout } from '@/components/layout/DashboardLayout';
import { AIChatbot } from '@/components/support/AIChatbot';
import { Button } from '@/components/ui/button';
import { Mail, Phone, MessageCircle, Clock, ExternalLink } from 'lucide-react';

const Support = () => {
  return (
    <DashboardLayout title="Help & Support" subtitle="Get assistance from our team or AI assistant">
      <div className="max-w-4xl mx-auto">
        <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
          {/* Contact Card - Email */}
          <div className="bg-card border border-border rounded-xl p-6">
            <div className="flex items-center gap-4 mb-4">
              <div className="p-3 rounded-xl bg-primary/10">
                <Mail className="w-6 h-6 text-primary" />
              </div>
              <div>
                <h3 className="font-semibold text-foreground">Email Support</h3>
                <p className="text-sm text-muted-foreground">Get in touch with Team 67</p>
              </div>
            </div>
            <a
              href="mailto:team67@stockbot.com"
              className="flex items-center justify-between p-4 rounded-lg bg-secondary/30 hover:bg-secondary/50 transition-colors group"
            >
              <span className="font-mono text-foreground">team67@stockbot.com</span>
              <ExternalLink className="w-4 h-4 text-muted-foreground group-hover:text-primary transition-colors" />
            </a>
            <div className="flex items-center gap-2 mt-4 text-sm text-muted-foreground">
              <Clock className="w-4 h-4" />
              <span>Response within 24 hours</span>
            </div>
          </div>

          {/* Contact Card - Phone */}
          <div className="bg-card border border-border rounded-xl p-6">
            <div className="flex items-center gap-4 mb-4">
              <div className="p-3 rounded-xl bg-accent/10">
                <Phone className="w-6 h-6 text-accent" />
              </div>
              <div>
                <h3 className="font-semibold text-foreground">Phone Support</h3>
                <p className="text-sm text-muted-foreground">Speak with our team directly</p>
              </div>
            </div>
            <a
              href="tel:+18005551234"
              className="flex items-center justify-between p-4 rounded-lg bg-secondary/30 hover:bg-secondary/50 transition-colors group"
            >
              <span className="font-mono text-foreground">+1 (800) 555-1234</span>
              <ExternalLink className="w-4 h-4 text-muted-foreground group-hover:text-accent transition-colors" />
            </a>
            <div className="flex items-center gap-2 mt-4 text-sm text-muted-foreground">
              <Clock className="w-4 h-4" />
              <span>Mon-Fri, 9AM - 6PM EST</span>
            </div>
          </div>
        </div>

        {/* AI Chatbot Info */}
        <div className="bg-gradient-surface border border-border rounded-xl p-6">
          <div className="flex items-start gap-4">
            <div className="p-3 rounded-xl bg-primary/10">
              <MessageCircle className="w-6 h-6 text-primary" />
            </div>
            <div className="flex-1">
              <h3 className="font-semibold text-foreground mb-2">AI Assistant - StockBot AI</h3>
              <p className="text-muted-foreground mb-4">
                Get instant help from our AI assistant. It can answer questions about robot operations, 
                troubleshoot common issues, and guide you through warehouse management tasks.
              </p>
              <div className="flex flex-wrap gap-2">
                <span className="px-3 py-1 rounded-full bg-secondary text-sm text-foreground">Robot Control</span>
                <span className="px-3 py-1 rounded-full bg-secondary text-sm text-foreground">QR Scanning</span>
                <span className="px-3 py-1 rounded-full bg-secondary text-sm text-foreground">Maintenance</span>
                <span className="px-3 py-1 rounded-full bg-secondary text-sm text-foreground">WiFi Setup</span>
                <span className="px-3 py-1 rounded-full bg-secondary text-sm text-foreground">Calibration</span>
              </div>
            </div>
          </div>
        </div>

        {/* Operating Requirements */}
        <div className="mt-8">
          <h2 className="text-xl font-bold text-foreground mb-4">Website Operating Requirements</h2>
          <div className="bg-card border border-border rounded-xl p-6">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <h4 className="font-medium text-foreground mb-3">Browser Requirements</h4>
                <ul className="space-y-2 text-sm text-muted-foreground">
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-success" />
                    Chrome 90+ (Recommended)
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-success" />
                    Firefox 88+
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-success" />
                    Safari 14+
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-success" />
                    Edge 90+
                  </li>
                </ul>
              </div>
              <div>
                <h4 className="font-medium text-foreground mb-3">Network Requirements</h4>
                <ul className="space-y-2 text-sm text-muted-foreground">
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-primary" />
                    Stable internet connection (5 Mbps+)
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-primary" />
                    WebSocket support enabled
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-primary" />
                    Port 443 (HTTPS) access
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-primary" />
                    Robot on same network as dashboard
                  </li>
                </ul>
              </div>
              <div>
                <h4 className="font-medium text-foreground mb-3">Robot Requirements</h4>
                <ul className="space-y-2 text-sm text-muted-foreground">
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-accent" />
                    ROS Noetic or ROS2 Humble
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-accent" />
                    QR code scanner camera
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-accent" />
                    WiFi 5GHz connectivity
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-accent" />
                    Battery monitoring system
                  </li>
                </ul>
              </div>
              <div>
                <h4 className="font-medium text-foreground mb-3">User Permissions</h4>
                <ul className="space-y-2 text-sm text-muted-foreground">
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-warning" />
                    Valid operator credentials
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-warning" />
                    Assigned warehouse access
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-warning" />
                    Robot control authorization
                  </li>
                  <li className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-warning" />
                    Data export privileges
                  </li>
                </ul>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Floating Chatbot */}
      <AIChatbot />
    </DashboardLayout>
  );
};

export default Support;
