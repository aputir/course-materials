#import "../course/theme.typ": *
#import "breakout/toc.typ": *
#import "breakout/rules.typ": *
#import "breakout-phase-02/goals.typ": *
#import "breakout-phase-02/levels.typ": *
#import "breakout-phase-02/bricks.typ": *
#import "breakout-phase-02/explosion.typ": *
#import "breakout-phase-02/powerups.typ": *
#import "breakout-phase-02/states.typ": *
#import "breakout-phase-02/persistence.typ": *
#import "breakout-phase-02/leaderboard.typ": *
#import "breakout-phase-02/gui.typ": *
#import "breakout-phase-02/architecture.typ": *
#import "breakout-phase-02/bonus.typ": *
#import "breakout-phase-02/milestones.typ": *
#import "breakout-phase-02/delivery.typ": *
#import "breakout-phase-02/evaluation.typ": *

#show: course-document.with(
  kind: "فاز پروژه",
  title: "توسعه و معماری بازی Breakout",
  subtitle: "مراحل داده‌محور، انواع آجر و پاورآپ، مدیریت وضعیت، ذخیره‌سازی و جدول امتیازها",
  number: "02",
)

#set par(justify: true)

#breakout-toc-page()
#pagebreak()

#breakout-rules-page()

#breakout-phase2-goals-page()

#breakout-phase2-levels-page()

#breakout-phase2-bricks-page()

#breakout-phase2-explosion-page()

#breakout-phase2-powerups-page()

#breakout-phase2-states-page()

#breakout-phase2-persistence-page()

#breakout-phase2-leaderboard-page()

#breakout-phase2-gui-page()

#breakout-phase2-architecture-page()

#breakout-phase2-bonus-page()

#breakout-phase2-milestones-page()

#breakout-phase2-delivery-page()

#breakout-phase2-evaluation-page()
