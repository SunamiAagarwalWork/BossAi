/// Section identifiers used by the scroll engine and sticky navigation bar.
enum SectionId {
  hero,
  problem,
  threeLayers,
  services,
  whyBossAi,
  about,
  contact,
}

/// Centralized copy and structured data for BossAi.
/// All metrics/statistics are clearly marked as placeholders per brand guidelines.
abstract final class AppContent {
  static const String brandName = 'BossAi';
  static const String tagline =
      'AI tools and data intelligence for pharmaceutical and life-science teams.';
  static const String location = 'Jaipur, India';
  static const String teamSize = '2–10 Specialists';
  static const String founderName = 'Mr. Naresh Kumar';
  static const String founderTitle = 'Founder & CEO';
  static const String contactEmail = 'hello@bossai.tech';

  // Navigation items
  static const List<({SectionId id, String label})> navItems = [
    (id: SectionId.problem, label: 'Challenge'),
    (id: SectionId.threeLayers, label: 'Platform'),
    (id: SectionId.services, label: 'Services'),
    (id: SectionId.whyBossAi, label: 'Outcomes'),
    (id: SectionId.about, label: 'About'),
  ];

  // 1. Hero
  static const String heroEyebrow = 'PHARMA & LIFE-SCIENCE AI';
  static const String heroHeadline =
      'Faster, clearer drug\ndevelopment with AI.';
  static const String heroSubheadline =
      'BossAi transforms fragmented clinical, laboratory, and regulatory data into structured intelligence—helping life-science teams move from molecule to milestone with fewer errors and complete clarity.';
  static const String heroPrimaryCta = 'Talk to us';
  static const String heroSecondaryCta = 'Our solutions';

  // 2. The Problem
  static const String problemEyebrow = 'THE BOTTLENECK';
  static const String problemHeading =
      'Discovery moves fast.\nYour data still slows it down.';
  static const String problemBody =
      'Critical breakthroughs stall not from a lack of science, but from disconnected systems, manual validation, and years of unstructured records.';

  static const List<({String title, String subtitle, String code})>
      problemPoints = [
    (
      code: '01',
      title: 'Too Slow',
      subtitle:
          'Weeks lost reconciling trial spreadsheets, assay outputs, and scattered lab logs before teams can act.',
    ),
    (
      code: '02',
      title: 'Too Expensive',
      subtitle:
          'Manual data curation and avoidable protocol rework quietly drain R&D budgets across every phase.',
    ),
    (
      code: '03',
      title: 'Messy Data',
      subtitle:
          'Siloed LIMS, clinical EDC exports, PDFs, and research archives rarely share a clean, unified schema.',
    ),
  ];

  // 3. Three Layers Pinned Story
  static const List<
      ({
        String eyebrow,
        String heading,
        String body,
      })> threeLayersCopy = [
    (
      eyebrow: 'LAYER 01 — FOUNDATION',
      heading: 'Your data &\nsystems, connected.',
      body:
          'Lab assays, clinical trial feeds, regulatory filings, and research archives stay in place while BossAi maps every source into a unified white-light topology.',
    ),
    (
      eyebrow: 'LAYER 02 — INTELLIGENCE',
      heading: 'BossAi Semantic\nIntelligence.',
      body:
          'Fragmented domain silos—Clinical, Research, Regulatory, Manufacturing, and Safety—converge into one governed BossAi Knowledge layer with full lineage.',
    ),
    (
      eyebrow: 'LAYER 03 — APPLICATIONS',
      heading: 'Agents &\nclarity at scale.',
      body:
          'Decision-ready dashboards, audit-traceable AI copilots, and automated workflows sit directly on top of verified pharma context.',
    ),
  ];

  static const List<String> foundationNodeLabels = [
    'Lab Data',
    'Clinical Trials',
    'Regulatory Docs',
    'Research Papers',
    'LIMS',
    'Genomics',
    'Safety Logs',
    'Batch Records',
  ];

  static const List<String> intelligenceDomains = [
    'Clinical',
    'Research',
    'Regulatory',
    'Manufacturing',
    'Safety',
  ];

  static const String knowledgePillLabel = 'BossAi Knowledge';

  static const String typewriterPrompt =
      'Summarize trial delays, highlight data risks, and suggest next steps.';

  // 4. Services
  static const String servicesEyebrow = 'CAPABILITIES';
  static const String servicesHeading =
      'Focused AI & data\nengineering for R&D.';
  static const String servicesSubheading =
      'Purpose-built systems engineered for the precision, traceability, and speed required by modern pharmaceutical teams.';

  static const List<({String tag, String title, String description})> services =
      [
    (
      tag: '01 / SOFTWARE',
      title: 'AI Tools',
      description:
          'Domain-tuned extraction, document review, and literature synthesis tools built around scientific terminology and strict citation.',
    ),
    (
      tag: '02 / PIPELINES',
      title: 'Data Engineering & Cleaning',
      description:
          'Automated ingestion, normalization, and schema harmonization across messy lab exports, clinical datasets, and legacy archives.',
    ),
    (
      tag: '03 / INSIGHT',
      title: 'Analytics Dashboards',
      description:
          'Real-time operational visibility into trial milestones, protocol deviations, sample pipelines, and quality metrics.',
    ),
    (
      tag: '04 / AUTOMATION',
      title: 'Custom AI Agents',
      description:
          'Traceable AI copilots that query internal knowledge, flag anomalies early, and draft structured summaries for human review.',
    ),
  ];

  // 5. Why BossAi
  static const String whyEyebrow = 'THE OUTCOME';
  static const String whyHeading =
      'Built for speed,\naccuracy, and clarity.';
  static const String whyNote =
      'Metrics shown below use clearly marked placeholder benchmarks for illustration until live client baselines are connected.';

  static const List<
      ({
        String title,
        String prefix,
        double targetValue,
        String suffix,
        String placeholderLabel,
        String description,
      })> outcomeMetrics = [
    (
      title: 'Faster',
      prefix: '',
      targetValue: 3.0,
      suffix: 'x',
      placeholderLabel: '[Placeholder Target]',
      description:
          'Accelerated data preparation and cross-study synthesis cycles without compromising scientific rigor.',
    ),
    (
      title: 'Fewer Errors',
      prefix: '-',
      targetValue: 65,
      suffix: '%',
      placeholderLabel: '[Placeholder Target]',
      description:
          'Automated schema checks and lineage verification catch inconsistencies before regulatory or trial review.',
    ),
    (
      title: 'More Clarity',
      prefix: '',
      targetValue: 100,
      suffix: '%',
      placeholderLabel: '[Placeholder Target]',
      description:
          'Every AI summary and metric traces directly back to its underlying clinical, lab, or regulatory source.',
    ),
  ];

  // 6. About & Founder
  static const String aboutEyebrow = 'ABOUT BOSSAI';
  static const String aboutHeading =
      'Lean, senior engineering\nfrom Jaipur to global labs.';
  static const String aboutVision =
      'Founded by Mr. Naresh Kumar in Jaipur, India, BossAi is a focused team of 2–10 builders dedicated to removing data friction from pharmaceutical and life-science innovation. We believe scientific teams deserve transparent, auditable AI tools—not bloated enterprise software.';
  static const String aboutSecondary =
      'By working closely with R&D, clinical operations, and data teams, we ship clean pipelines and tailored AI workflows in weeks rather than quarters.';

  // 7. Contact & Footer
  static const String contactEyebrow = 'GET IN TOUCH';
  static const String contactHeading =
      'Ready to bring clarity\nto your R&D data?';
  static const String contactSubheading =
      'Share what your team is working on. We respond directly from our Jaipur studio with a practical technical plan.';
}
