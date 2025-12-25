import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { fetchFaqs } from '@/lib/api';
import { DashboardLayout } from '@/components/layout/DashboardLayout';
import { ChevronDown, HelpCircle, Search } from 'lucide-react';
import { cn } from '@/lib/utils';

const FAQ = () => {
  const { data: faqData = [] } = useQuery({ queryKey: ['faqs'], queryFn: fetchFaqs });
  const [openIndex, setOpenIndex] = useState<number | null>(0);
  const [searchQuery, setSearchQuery] = useState('');

  const filteredFaq = faqData.filter(
    (item: any) =>
      item.question.toLowerCase().includes(searchQuery.toLowerCase()) ||
      item.answer.toLowerCase().includes(searchQuery.toLowerCase())
  );

  return (
    <DashboardLayout title="FAQ" subtitle="Frequently asked questions about the warehouse robot">
      <div className="max-w-3xl mx-auto">
        {/* Search */}
        <div className="relative mb-8">
          <Search className="absolute left-4 top-1/2 -translate-y-1/2 w-5 h-5 text-muted-foreground" />
          <input
            type="text"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Search FAQ..."
            className="w-full h-12 pl-12 pr-4 rounded-xl bg-card border border-border text-foreground placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/50"
          />
        </div>

        {/* FAQ Items */}
        <div className="space-y-3">
          {filteredFaq.map((item, index) => (
            <div
              key={index}
              className="bg-card border border-border rounded-xl overflow-hidden"
            >
              <button
                onClick={() => setOpenIndex(openIndex === index ? null : index)}
                className="w-full flex items-center justify-between p-5 text-left"
              >
                <div className="flex items-center gap-4">
                  <div className="p-2 rounded-lg bg-primary/10 flex-shrink-0">
                    <HelpCircle className="w-5 h-5 text-primary" />
                  </div>
                  <span className="font-medium text-foreground">{item.question}</span>
                </div>
                <ChevronDown
                  className={cn(
                    'w-5 h-5 text-muted-foreground transition-transform duration-200',
                    openIndex === index && 'rotate-180'
                  )}
                />
              </button>
              <div
                className={cn(
                  'overflow-hidden transition-all duration-300',
                  openIndex === index ? 'max-h-96' : 'max-h-0'
                )}
              >
                <div className="px-5 pb-5 pt-0">
                  <div className="pl-14 text-muted-foreground leading-relaxed">
                    {item.answer}
                  </div>
                </div>
              </div>
            </div>
          ))}
        </div>

        {filteredFaq.length === 0 && (
          <div className="text-center py-12">
            <HelpCircle className="w-12 h-12 mx-auto text-muted-foreground mb-4" />
            <p className="text-muted-foreground">No FAQ items match your search.</p>
          </div>
        )}

        {/* Additional Info */}
        <div className="mt-8 bg-primary/5 border border-primary/20 rounded-xl p-6">
          <h3 className="font-semibold text-foreground mb-2">Can't find what you're looking for?</h3>
          <p className="text-muted-foreground text-sm">
            Visit the Help & Support section to chat with our AI assistant or contact the support team directly.
          </p>
        </div>
      </div>
    </DashboardLayout>
  );
};

export default FAQ;
