import 'app_strings.dart';

/// Locale-aware wrapper around [S].
/// English values delegate to [S] constants; Nepali values are provided inline.
/// Obtain via [appTranslationsProvider] — never construct directly.
class AppTranslations {
  final String locale;
  const AppTranslations(this.locale);

  bool get _ne => locale == 'ne';

  // ── App ────────────────────────────────────────────────────────────────────
  String get appName => S.appName;

  // ── Landing ────────────────────────────────────────────────────────────────
  String get landingSlogan1    => _ne ? 'तपाईंको '   : S.landingSlogan1;
  String get landingActions    => _ne ? 'कार्यहरू'    : S.landingActions;
  String get landingSlogan2    => _ne ? '। तपाईंको '  : S.landingSlogan2;
  String get landingSchool     => _ne ? 'विद्यालय'    : S.landingSchool;
  String get landingSlogan3    => _ne ? '।\nतपाईंको ' : S.landingSlogan3;
  String get landingPlanet     => _ne ? 'ग्रह'        : S.landingPlanet;
  String get landingSlogan4    => _ne ? '।'           : S.landingSlogan4;
  String get landingGetStarted => _ne ? 'सुरु गर्नुहोस्' : S.landingGetStarted;
  String get landingLogIn      => _ne ? 'लग इन'      : S.landingLogIn;

  // ── Role Selection ─────────────────────────────────────────────────────────
  String get roleSelectTitle    => _ne ? 'तपाईं को हुनुहुन्छ?'                                     : S.roleSelectTitle;
  String get roleSelectSubtitle => _ne ? 'जारी राख्न आफ्नो भूमिका छान्नुहोस्'                   : S.roleSelectSubtitle;
  String get roleStudent        => _ne ? 'विद्यार्थी'                                              : S.roleStudent;
  String get roleStudentDesc    => _ne ? 'आफ्नो कार्बन फुटप्रिन्ट ट्र्याक गर्नुहोस् र XP कमाउनुहोस्' : S.roleStudentDesc;
  String get roleTeacher        => _ne ? 'शिक्षक'                                                 : S.roleTeacher;
  String get roleTeacherDesc    => _ne ? 'आफ्नो कक्षा निगरानी गर्नुहोस् र सामग्री साझा गर्नुहोस्'  : S.roleTeacherDesc;
  String get rolePrincipal      => _ne ? 'प्रधानाध्यापक'                                          : S.rolePrincipal;
  String get rolePrincipalDesc  => _ne ? 'विद्यालयव्यापी दिगोपन प्रगति हेर्नुहोस्'                : S.rolePrincipalDesc;
  String get roleContinue       => _ne ? 'जारी राख्नुहोस्'                                        : S.roleContinue;

  // ── Login ──────────────────────────────────────────────────────────────────
  String get loginTitle          => _ne ? 'आफ्नो कक्षामा सामेल हुनुहोस्'                         : S.loginTitle;
  String get loginSubtitle       => _ne ? 'इको-योद्धा कक्षामा सामेल हुन विवरण प्रविष्ट गर्नुहोस्' : S.loginSubtitle;
  String get loginNameHint       => _ne ? 'तपाईंको नाम'                                          : S.loginNameHint;
  String get loginPinHint        => _ne ? '६-अंकको PIN कोड'                                      : S.loginPinHint;
  String get loginClassCodeHint  => _ne ? 'कक्षा कोड'                                            : S.loginClassCodeHint;
  String get loginButton         => _ne ? 'कक्षामा सामेल हुनुहोस्'                               : S.loginButton;
  String get loginNeedCode       => _ne ? 'कक्षा कोड चाहिन्छ? शिक्षकलाई सोध्नुहोस्'             : S.loginNeedCode;
  String get loginWhyJoin        => _ne ? 'किन सामेल हुने?'                                      : S.loginWhyJoin;
  String get loginWhyXp          => _ne ? 'XP कमाउनुहोस्'                                        : S.loginWhyXp;
  String get loginWhyTrack       => _ne ? 'प्रभाव ट्र्याक'                                       : S.loginWhyTrack;
  String get loginWhyCompete     => _ne ? 'प्रतिस्पर्धा'                                         : S.loginWhyCompete;
  String get loginWhyHabits      => _ne ? 'बानी बनाउनुहोस्'                                      : S.loginWhyHabits;
  String get loginTeacherTitle   => _ne ? 'शिक्षक लगइन'                                          : S.loginTeacherTitle;
  String get loginTeacherEmail   => _ne ? 'इमेल ठेगाना'                                          : S.loginTeacherEmail;
  String get loginTeacherPassword => _ne ? 'पासवर्ड'                                             : S.loginTeacherPassword;
  String get loginTeacherButton  => _ne ? 'लग इन'                                               : S.loginTeacherButton;

  // ── Onboarding ─────────────────────────────────────────────────────────────
  String get onboardingTitle       => _ne ? 'इको प्रोफाइल सेटअप'                     : S.onboardingTitle;
  String get onboardingStreak      => _ne ? 'दिन स्ट्रीक'                             : S.onboardingStreak;
  String get onboardingStep1       => _ne ? 'तपाईंको बारेमा'                          : S.onboardingStep1;
  String get onboardingStep2       => _ne ? 'विद्यालय यात्रा'                         : S.onboardingStep2;
  String get onboardingStep3       => _ne ? 'घरको ऊर्जा'                             : S.onboardingStep3;
  String get onboardingStep4       => _ne ? 'बानीहरू'                                : S.onboardingStep4;
  String get onboardingStep5       => _ne ? 'पूर्वावलोकन'                             : S.onboardingStep5;
  String get onboardingGrade       => _ne ? 'तपाईं कुन कक्षामा हुनुहुन्छ?'           : S.onboardingGrade;
  String get onboardingAge         => _ne ? 'तपाईंको उमेर के हो?'                    : S.onboardingAge;
  String get onboardingDistance    => _ne ? 'घरबाट विद्यालयसम्म कति टाढा छ?'         : S.onboardingDistance;
  String get onboardingTransport   => _ne ? 'तपाईं सामान्यतया विद्यालय कसरी जानुहुन्छ?' : S.onboardingTransport;
  String get onboardingEnergyType  => _ne ? 'घरमा मुख्य ऊर्जा स्रोत के हो?'          : S.onboardingEnergyType;
  String get onboardingCookingFuel => _ne ? 'घरमा खाना पकाउन कुन इन्धन प्रयोग हुन्छ?' : S.onboardingCookingFuel;
  String get onboardingWaterSource => _ne ? 'घरको पानी कहाँबाट आउँछ?'               : S.onboardingWaterSource;
  String get onboardingAgriculture => _ne ? 'तपाईंको परिवारसँग कृषि जमिन छ?'        : S.onboardingAgriculture;
  String get onboardingNext        => _ne ? 'अर्को'                                  : S.onboardingNext;
  String get onboardingBack        => _ne ? 'पछाडि'                                  : S.onboardingBack;
  String get onboardingFinish      => _ne ? 'समाप्त'                                 : S.onboardingFinish;

  // ── Climate Identity ───────────────────────────────────────────────────────
  String get climateIdentityTitle    => _ne ? 'तपाईंको जलवायु पहिचान'                                                 : S.climateIdentityTitle;
  String get climateIdentitySubtitle => _ne ? 'तपाईंको प्रोफाइलको आधारमा, तपाईं...'                                  : S.climateIdentitySubtitle;
  String get climateIdentityBadge    => _ne ? 'नयाँ योद्धा'                                                          : S.climateIdentityBadge;
  String get climateIdentityDesc     => _ne ? 'हरेक किंवदन्ती कतैबाट सुरु हुन्छ। तपाईं एक इको-योद्धाको रूपमा पहिलो कदम चाल्दै हुनुहुन्छ!' : S.climateIdentityDesc;
  String get climateIdentityXp      => _ne ? 'सुरुमा ० XP'                                                           : S.climateIdentityXp;
  String get climateIdentityButton   => _ne ? 'मेरो यात्रा सुरु गर्नुहोस्'                                           : S.climateIdentityButton;

  // ── Student Dashboard ──────────────────────────────────────────────────────
  String get dashboardImpact        => _ne ? 'आजको प्रभाव'          : S.dashboardImpact;
  String get dashboardCo2Saved      => _ne ? 'CO₂ बचत'              : S.dashboardCo2Saved;
  String get dashboardXp            => _ne ? 'XP अंक'               : S.dashboardXp;
  String get dashboardStreak        => _ne ? 'दिन स्ट्रीक'           : S.dashboardStreak;
  String get dashboardBadge         => _ne ? 'हालको ब्याज'           : S.dashboardBadge;
  String get dashboardQuickActions  => _ne ? 'द्रुत कार्यहरू'        : S.dashboardQuickActions;
  String get dashboardCheckIn       => _ne ? 'दैनिक चेक-इन'         : S.dashboardCheckIn;
  String get dashboardQuiz          => _ne ? 'क्विज गर्नुहोस्'       : S.dashboardQuiz;
  String get dashboardRanking       => _ne ? 'कक्षा र्याङ्किङ'       : S.dashboardRanking;
  String get dashboardProfile       => _ne ? 'प्रोफाइल हेर्नुहोस्'   : S.dashboardProfile;
  String get dashboardScore         => _ne ? 'दिगोपन स्कोर'          : S.dashboardScore;
  String get dashboardWeekly        => _ne ? 'साप्ताहिक उत्सर्जन बचत' : S.dashboardWeekly;
  String get dashboardChallenge     => _ne ? 'आजको चुनौती'           : S.dashboardChallenge;
  String get dashboardChallengeXp   => _ne ? '+२० XP'               : S.dashboardChallengeXp;
  String get dashboardStartNow      => _ne ? 'अहिले सुरु गर्नुहोस्'  : S.dashboardStartNow;
  String get dashboardChallengeEarn => _ne ? 'यो पूरा गरेर कमाउनुहोस्' : S.dashboardChallengeEarn;
  String get profileMyJourney       => _ne ? 'मेरो यात्रा'           : S.profileMyJourney;
  String get profileXpToReach       => _ne ? 'पुग्नका लागि XP'       : S.profileXpToReach;
  String get profileMaxLevel        => _ne ? 'तपाईंले उच्चतम स्तर पुग्नुभयो!' : S.profileMaxLevel;

  // ── Bottom Nav (student) ───────────────────────────────────────────────────
  String get navHome     => _ne ? 'होम'          : S.navHome;
  String get navCheckIn  => _ne ? 'चेक-इन'       : S.navCheckIn;
  String get navAnalysis => _ne ? 'विश्लेषण'     : S.navAnalysis;
  String get navClass    => _ne ? 'कक्षा'        : S.navClass;
  String get navLearn    => _ne ? 'सिक्नुहोस्'   : S.navLearn;

  // ── Check-in ───────────────────────────────────────────────────────────────
  String get checkInTitle    => _ne ? 'दैनिक चेक-इन'                 : S.checkInTitle;
  String get checkInSubtitle => _ne ? 'सानो कार्य आज, ठूलो प्रभाव भोलि!' : S.checkInSubtitle;
  String get checkInHero     => _ne ? 'राम्रो काम!'                  : S.checkInHero;
  String get checkInHeroSub  => _ne ? 'आजको प्रभाव हेर्न सबै प्रश्नहरू उत्तर दिनुहोस्।' : S.checkInHeroSub;
  String get checkInEarnXp   => _ne ? 'XP कमाउनुहोस्'               : S.checkInEarnXp;
  String get checkInEarnXpSub => _ne ? 'बढी कमाउन दैनिक उत्तर दिनुहोस्' : S.checkInEarnXpSub;
  String get checkInTravel   => _ne ? 'यात्रा'                       : S.checkInTravel;
  String get checkInFood     => _ne ? 'खाना र पानी'                  : S.checkInFood;
  String get checkInWaste    => _ne ? 'फोहोर'                        : S.checkInWaste;
  String get checkInEnergy   => _ne ? 'ऊर्जा'                        : S.checkInEnergy;
  String get checkInQ1Travel  => _ne ? 'आज विद्यालय कसरी गयौ?'       : S.checkInQ1Travel;
  String get checkInQ2Travel  => _ne ? 'आज घर कसरी फर्कँदै छौ?'      : S.checkInQ2Travel;
  String get checkInQ1Food    => _ne ? 'आज दिउँसो के खायौ?'          : S.checkInQ1Food;
  String get checkInFoodHomeCook  => _ne ? 'घरमा पकाएको खाना'        : S.checkInFoodHomeCook;
  String get checkInFoodCanteen   => _ne ? 'क्यान्टिन / विद्यालय खाना' : S.checkInFoodCanteen;
  String get checkInFoodPackaged  => _ne ? 'प्याकेज खाना'            : S.checkInFoodPackaged;
  String get checkInFoodSkipped   => _ne ? 'दिउँसोको खाना छोड्यो'    : S.checkInFoodSkipped;
  String get checkInQ2Food    => _ne ? 'तपाईंको खानामा यी मध्ये के थियो?' : S.checkInQ2Food;
  String get checkInFoodChicken   => _ne ? 'कुखुरा / मासु'           : S.checkInFoodChicken;
  String get checkInFoodEgg       => _ne ? 'अण्डा'                   : S.checkInFoodEgg;
  String get checkInFoodDairy     => _ne ? 'दुग्ध उत्पादन'           : S.checkInFoodDairy;
  String get checkInFoodVeg       => _ne ? 'सब्जी मात्र'             : S.checkInFoodVeg;
  String get checkInQ3Food    => _ne ? 'थालीमा कति छोड्यौ?'          : S.checkInQ3Food;
  String get checkInFoodFinished  => _ne ? 'सबै खाइयो'               : S.checkInFoodFinished;
  String get checkInFoodSmallBit  => _ne ? 'थोरै बाँकी'              : S.checkInFoodSmallBit;
  String get checkInFoodQuiteBit  => _ne ? 'केही बाँकी'              : S.checkInFoodQuiteBit;
  String get checkInFoodALot      => _ne ? 'धेरै बाँकी'              : S.checkInFoodALot;
  String get checkInQ4Food    => _ne ? 'आज पुन: प्रयोगयोग्य बोतल प्रयोग गर्यौ?' : S.checkInQ4Food;
  String get checkInQ1Waste   => _ne ? 'आज कुन प्लास्टिक सामान फाल्यौ?' : S.checkInQ1Waste;
  String get checkInWasteSnackPkt      => _ne ? 'खाजाको प्याकेट'      : S.checkInWasteSnackPkt;
  String get checkInWastePlasticBottle => _ne ? 'प्लास्टिक बोतल'      : S.checkInWastePlasticBottle;
  String get checkInWasteTissuesPaper  => _ne ? 'टिस्यू / कागजका पाना' : S.checkInWasteTissuesPaper;
  String get checkInQ2Waste   => _ne ? 'आज कुन कागज सामान प्रयोग गर्यौ?' : S.checkInQ2Waste;
  String get checkInQ3Waste   => _ne ? 'आज कुल कति फोहोर फाल्यौ?'    : S.checkInQ3Waste;
  String get checkInWasteNone     => _ne ? 'केही छैन'                  : S.checkInWasteNone;
  String get checkInWasteLittle   => _ne ? 'थोरै'                      : S.checkInWasteLittle;
  String get checkInWasteLot      => _ne ? 'धेरै'                      : S.checkInWasteLot;
  String get checkInQ4Waste   => _ne ? 'फोहोर कसरी फाल्यौ?'           : S.checkInQ4Waste;
  String get checkInWasteSortedBin  => _ne ? 'छुट्याइएको / रिसाइकल डस्टबिन' : S.checkInWasteSortedBin;
  String get checkInWasteMixedBin   => _ne ? 'मिश्रित डस्टबिन'         : S.checkInWasteMixedBin;
  String get checkInWasteLeftAround => _ne ? 'वरिपरि छोड्यो'           : S.checkInWasteLeftAround;
  String get checkInQ10Energy => _ne ? 'आज खाली कोठामा कति पिरियड बत्ती बलिरह्यो?' : S.checkInQ10Energy;
  String get checkInQ11Energy => _ne ? 'आज खाली कोठामा कति पिरियड पंखा चल्यो?'    : S.checkInQ11Energy;
  String get checkInQ12Energy => _ne ? 'आज कक्षापछि प्रोजेक्टर कति पिरियड चालु थियो?' : S.checkInQ12Energy;
  String get checkInEnergyPeriodsHint => _ne ? '४५ मिनेट प्रत्येक'     : S.checkInEnergyPeriodsHint;
  String get checkInEnergyNotSure   => _ne ? 'थाहा छैन'                : S.checkInEnergyNotSure;
  String get checkInEnergyNotLeftOn => _ne ? 'बालिएको थिएन'            : S.checkInEnergyNotLeftOn;
  String get checkInWalk     => _ne ? 'हिँड्नु'                      : S.checkInWalk;
  String get checkInBicycle  => _ne ? 'साइकल'                        : S.checkInBicycle;
  String get checkInTempo    => _ne ? 'सफा टेम्पो'                   : S.checkInTempo;
  String get checkInBus      => _ne ? 'विद्यालय बस'                  : S.checkInBus;
  String get checkInMotorbike => _ne ? 'मोटरबाइक'                    : S.checkInMotorbike;
  String get checkInCar      => _ne ? 'कार'                          : S.checkInCar;
  String get checkInYes      => _ne ? 'हो'                           : S.checkInYes;
  String get checkInNo       => _ne ? 'होइन'                         : S.checkInNo;
  String get checkInNext     => _ne ? 'अर्को'                        : S.checkInNext;
  String get checkInSubmit   => _ne ? 'मेरो प्रभाव हेर्नुहोस्'       : S.checkInSubmit;

  // ── CO₂ Result ─────────────────────────────────────────────────────────────
  String get resultTitle      => _ne ? 'आजको प्रभाव'               : S.resultTitle;
  String get resultCo2Today   => _ne ? 'kg CO₂ आज'                 : S.resultCo2Today;
  String get resultXpEarned   => _ne ? 'XP कमाइयो'                 : S.resultXpEarned;
  String get resultStreak     => _ne ? 'दिन स्ट्रीक'               : S.resultStreak;
  String get resultBreakdown  => _ne ? 'विवरण'                      : S.resultBreakdown;
  String get resultTransport  => _ne ? 'यातायात'                    : S.resultTransport;
  String get resultFood       => _ne ? 'खाना'                       : S.resultFood;
  String get resultWaste      => _ne ? 'फोहोर'                      : S.resultWaste;
  String get resultShareBtn   => _ne ? 'मेरो प्रभाव साझा गर्नुहोस्' : S.resultShareBtn;
  String get resultDoneBtn    => _ne ? 'सम्पन्न'                    : S.resultDoneBtn;
  String get resultMetaphor1  => _ne ? 'यो एउटा रूख रोपे जस्तै हो! 🌳'                : S.resultMetaphor1;
  String get resultMetaphor2  => _ne ? '१२ फोन चार्ज गरे बराबर 🔋'                  : S.resultMetaphor2;
  String get resultMetaphor3  => _ne ? 'तपाईंले रूखलाई ३ दिनको CO₂बाट बचाउनुभयो! 🌱' : S.resultMetaphor3;

  // ── Class / Leaderboard ────────────────────────────────────────────────────
  String get classTitle        => _ne ? 'कक्षा'                  : S.classTitle;
  String get classLeaderboard  => _ne ? 'लिडरबोर्ड'              : S.classLeaderboard;
  String get classCarbonImpact => _ne ? 'कक्षाको कार्बन प्रभाव'  : S.classCarbonImpact;
  String get classAchievements => _ne ? 'उपलब्धिहरू'             : S.classAchievements;
  String get classRank         => _ne ? 'तपाईंको र्याङ्क'        : S.classRank;
  String get classCheckInRate  => _ne ? 'चेक-इन दर'              : S.classCheckInRate;
  String get classCo2Saved     => _ne ? 'यस साताको CO₂ बचत'      : S.classCo2Saved;
  String get classTopStudents  => _ne ? 'शीर्ष विद्यार्थीहरू'    : S.classTopStudents;

  // ── Learn ──────────────────────────────────────────────────────────────────
  String get learnTitle      => _ne ? 'जलवायु सिक्नुहोस्'      : S.learnTitle;
  String get learnVideos     => _ne ? 'भिडियोहरू'               : S.learnVideos;
  String get learnQuizzes    => _ne ? 'क्विजहरू'                : S.learnQuizzes;
  String get learnChallenges => _ne ? 'इको चुनौतीहरू'           : S.learnChallenges;
  String get learnXpReward   => _ne ? 'XP'                      : S.learnXpReward;
  String get learnWatchNow   => _ne ? 'अहिले हेर्नुहोस्'        : S.learnWatchNow;
  String get learnStartQuiz  => _ne ? 'क्विज सुरु गर्नुहोस्'   : S.learnStartQuiz;

  // ── Analysis ───────────────────────────────────────────────────────────────
  String get analysisTitle    => _ne ? 'कार्बन विश्लेषण'  : S.analysisTitle;
  String get analysisAiInsight => _ne ? 'AI अन्तरदृष्टि'  : S.analysisAiInsight;
  String get analysisWeekly   => _ne ? 'साप्ताहिक प्रवृत्ति' : S.analysisWeekly;
  String get analysisMonthly  => _ne ? 'मासिक औसत'        : S.analysisMonthly;

  // ── Teacher Dashboard ──────────────────────────────────────────────────────
  String get teacherTitle         => _ne ? 'शिक्षक ड्यासबोर्ड'                  : S.teacherTitle;
  String get teacherWelcome       => _ne ? 'स्वागत छ,'                           : S.teacherWelcome;
  String get teacherClassCode     => _ne ? 'कक्षा कोड'                           : S.teacherClassCode;
  String get teacherGenCode       => _ne ? 'नयाँ कोड उत्पन्न गर्नुहोस्'          : S.teacherGenCode;
  String get teacherShareCode     => _ne ? 'कोड साझा गर्नुहोस्'                  : S.teacherShareCode;
  String get teacherStudents      => _ne ? 'विद्यार्थीहरू'                        : S.teacherStudents;
  String get teacherParticipation => _ne ? 'आजको सहभागिता'                       : S.teacherParticipation;
  String get teacherCo2Saved      => _ne ? 'यस साताको CO₂ बचत'                   : S.teacherCo2Saved;
  String get teacherRanking       => _ne ? 'कक्षाहरूमध्ये'                       : S.teacherRanking;
  String get teacherTopStudents   => _ne ? 'शीर्ष सुधार गर्ने विद्यार्थीहरू'    : S.teacherTopStudents;
  String get teacherViewAll       => _ne ? 'सबै हेर्नुहोस्'                      : S.teacherViewAll;
  String get teacherViewDetails   => _ne ? 'विवरण हेर्नुहोस्'                    : S.teacherViewDetails;

  // ── Teacher Nav ────────────────────────────────────────────────────────────
  String get teacherNavDashboard => _ne ? 'ड्यासबोर्ड' : S.teacherNavDashboard;
  String get teacherNavContent   => _ne ? 'सामग्री'    : S.teacherNavContent;
  String get teacherNavQuizzes   => _ne ? 'क्विज'      : S.teacherNavQuizzes;
  String get teacherNavStudents  => _ne ? 'विद्यार्थी' : S.teacherNavStudents;

  // ── Principal ──────────────────────────────────────────────────────────────
  String get principalTitle         => _ne ? 'विद्यालय ड्यासबोर्ड'         : S.principalTitle;
  String get principalSchoolCo2     => _ne ? 'यस महिनाको विद्यालय CO₂'     : S.principalSchoolCo2;
  String get principalTopClasses    => _ne ? 'शीर्ष प्रदर्शन गर्ने कक्षाहरू' : S.principalTopClasses;
  String get principalParticipation => _ne ? 'समग्र सहभागिता'              : S.principalParticipation;

  // ── AI Analysis ────────────────────────────────────────────────────────────
  String get aiAnalysisTitle    => _ne ? 'AI विश्लेषण'                          : S.aiAnalysisTitle;
  String get aiAnalysisSubtitle => _ne ? 'AI द्वारा तपाईंको साप्ताहिक प्रभाव'  : S.aiAnalysisSubtitle;
  String get aiGreetingPrefix   => _ne ? 'राम्रो काम, '                          : S.aiGreetingPrefix;
  String get aiGreetingSubtext  => _ne ? 'यस साता तपाईंका कार्यहरूले वास्तविक परिवर्तन ल्याइरहेका छन्।' : S.aiGreetingSubtext;
  String get aiGreetingXpLabel  => _ne ? 'यस साता तपाईंले कमाउनुभयो'             : S.aiGreetingXpLabel;
  String get aiGreetingXpCaption => _ne ? 'जारी राख्नुहोस्! तपाईं आफ्नो प्रभाव र XP बढाउँदै हुनुहुन्छ।' : S.aiGreetingXpCaption;
  String get aiWeeklyTitle       => _ne ? 'तपाईंको साप्ताहिक प्रभाव अवलोकन'       : S.aiWeeklyTitle;
  String get aiStatCarbonLabel   => _ne ? 'कार्बन बचत'                            : S.aiStatCarbonLabel;
  String get aiStatCarbonUnit    => _ne ? 'kg CO₂e'                              : S.aiStatCarbonUnit;
  String get aiStatEnergyLabel   => _ne ? 'ऊर्जा बचत'                            : S.aiStatEnergyLabel;
  String get aiStatEnergyUnit    => _ne ? 'kWh'                                   : S.aiStatEnergyUnit;
  String get aiStatWaterLabel    => _ne ? 'पानी बचत'                              : S.aiStatWaterLabel;
  String get aiStatWaterUnit     => _ne ? 'L'                                      : S.aiStatWaterUnit;
  String get aiStatWasteLabel    => _ne ? 'फोहोर कटौती'                           : S.aiStatWasteLabel;
  String get aiStatWasteUnit     => _ne ? 'kg CO₂e'                              : S.aiStatWasteUnit;
  String get aiStatEnergyCap     => _ne ? 'हरियो यातायात'                         : S.aiStatEnergyCap;
  String get aiStatWaterCap      => _ne ? 'अझै ट्र्याक भएन'                       : S.aiStatWaterCap;
  String get aiStatWasteCap      => _ne ? 'दैनिक आधारसँग तुलना'                   : S.aiStatWasteCap;
  String get aiDataBannerPrefix  => _ne ? 'थप सटीक अन्तरदृष्टिको लागि '           : S.aiDataBannerPrefix;
  String get aiDataBannerSuffix  => _ne ? ' थप चेक-इन पूरा गर्नुहोस्'             : S.aiDataBannerSuffix;
  String get aiRealWorldTitle    => _ne ? 'वास्तविक संसारको प्रभाव'                : S.aiRealWorldTitle;
  String get aiRealWorldSubtitle => _ne ? 'यस साता तपाईंले के सम्भव बनाउनुभयो!'  : S.aiRealWorldSubtitle;
  String get aiPhonePrefix       => _ne ? 'बचाइएको एउटा '                         : S.aiPhonePrefix;
  String get aiPhoneBold         => _ne ? 'स्मार्टफोन'                             : S.aiPhoneBold;
  String get aiPhoneSuffix       => _ne ? ' पटक चार्ज गर्न पुग्ने'                : S.aiPhoneSuffix;
  String get aiLedPrefix         => _ne ? 'एउटा '                                  : S.aiLedPrefix;
  String get aiLedBold           => _ne ? 'LED बल्ब'                               : S.aiLedBold;
  String get aiLedSuffix         => _ne ? ' घण्टासम्म चलाउन पुग्ने'                : S.aiLedSuffix;
  String get aiTreePrefix        => _ne ? 'यो बराबर '                              : S.aiTreePrefix;
  String get aiTreeBold          => _ne ? 'रूख उगाउनु'                             : S.aiTreeBold;
  String get aiTreeSuffix        => _ne ? ' एक हप्तासम्म'                          : S.aiTreeSuffix;
  String get aiCarPrefix         => _ne ? 'कार चलाउनबाट जोगिनु '                  : S.aiCarPrefix;
  String get aiCarBold           => _ne ? 'km'                                     : S.aiCarBold;
  String get aiCarSuffix         => ''                                              ;
  String get aiRankBetterPrefix  => _ne ? 'तपाईं आफ्ना '                           : S.aiRankBetterPrefix;
  String get aiRankBetterSuffix  => _ne ? '% सहपाठीभन्दा राम्रो गर्दै हुनुहुन्छ!' : S.aiRankBetterSuffix;
  String get aiRankLabel         => _ne ? 'तपाईंको र्याङ्क'                        : S.aiRankLabel;
  String get aiRankTopPrefix     => _ne ? 'शीर्ष '                                 : S.aiRankTopPrefix;
  String get aiRankTopSuffix     => _ne ? '%'                                      : S.aiRankTopSuffix;
  String get aiInsightsTitle     => _ne ? 'AI अन्तरदृष्टि र सुझावहरू'             : S.aiInsightsTitle;
  String get aiInsightsLabel     => _ne ? 'AI सुझाव'                               : S.aiInsightsLabel;
  String get aiPotentialTitle    => _ne ? 'सम्भावित साप्ताहिक प्रभाव'              : S.aiPotentialTitle;
  String get aiPotentialSubtitle => _ne ? 'यी सुझावहरू पालना गरे:'                 : S.aiPotentialSubtitle;
  String get aiPotentialCo2      => _ne ? 'CO₂'                                   : S.aiPotentialCo2;
  String get aiPotentialEnergy   => _ne ? 'ऊर्जा'                                  : S.aiPotentialEnergy;
  String get aiPotentialWater    => _ne ? 'पानी'                                   : S.aiPotentialWater;
  String get aiPotentialNa       => _ne ? 'उपलब्ध छैन'                             : S.aiPotentialNa;
  String get aiClosingHeading    => _ne ? 'तपाईंले गर्ने हरेक सानो कार्यले ठूलो लहर सिर्जना गर्छ।'  : S.aiClosingHeading;
  String get aiClosingSubtext    => _ne ? 'तपाईं जस्ता विद्यार्थीहरूका कारण हाम्रो ग्रहको भविष्य उज्यालो छ।' : S.aiClosingSubtext;
  String get aiClosingButton     => _ne ? 'तपाईं फरक पारिरहनुभएको छ!'              : S.aiClosingButton;
  String get aiClosingCaption    => _ne ? 'जारी राख्नुहोस्, बढ्दै जानुहोस्!'       : S.aiClosingCaption;
  String get aiChangeUp          => _ne ? '↑ गत साताभन्दा'                         : S.aiChangeUp;
  String get aiChangeDown        => _ne ? '↓ गत साताभन्दा'                         : S.aiChangeDown;
  String get aiChangeNone        => _ne ? 'पहिलो साता'                             : S.aiChangeNone;

  // ── Common ─────────────────────────────────────────────────────────────────
  String get commonKg           => _ne ? 'kg'                                       : S.commonKg;
  String get commonXp           => _ne ? 'XP'                                       : S.commonXp;
  String get commonDays         => _ne ? 'दिन'                                      : S.commonDays;
  String get commonOk           => _ne ? 'ठीक छ'                                   : S.commonOk;
  String get commonCancel       => _ne ? 'रद्द गर्नुहोस्'                          : S.commonCancel;
  String get commonError        => _ne ? 'केही गलत भयो। फेरि प्रयास गर्नुहोस्।'   : S.commonError;
  String get commonLoading      => _ne ? 'लोड हुँदैछ...'                            : S.commonLoading;
  String get commonRetry        => _ne ? 'फेरि प्रयास'                              : S.commonRetry;
  String get commonLogOut       => _ne ? 'लग आउट'                                  : S.commonLogOut;
  String get commonLogOutConfirm => _ne ? 'के तपाईं साँच्चै लग आउट गर्न चाहनुहुन्छ?' : S.commonLogOutConfirm;
  String get commonGoodMorning  => _ne ? 'शुभ प्रभात,'                             : S.commonGoodMorning;

  // ── Onboarding (new single-page flow) ─────────────────────────────────────
  String get onboardingDistanceQ   => _ne ? 'तपाईंको घर विद्यालयबाट कति टाढा छ?' : S.onboardingDistanceQ;
  String get onboardingAreaQ       => _ne ? 'तपाईं कस्तो क्षेत्रमा बस्नुहुन्छ?'  : S.onboardingAreaQ;
  String get onboardingDistanceLt1  => _ne ? '१ किमी भन्दा कम'                    : S.onboardingDistanceLt1;
  String get onboardingDistance1t3  => _ne ? '१–३ किमी'                           : S.onboardingDistance1t3;
  String get onboardingDistance3t5  => _ne ? '३–५ किमी'                           : S.onboardingDistance3t5;
  String get onboardingDistance5t10 => _ne ? '५–१० किमी'                          : S.onboardingDistance5t10;
  String get onboardingDistanceGt10 => _ne ? '१० किमी भन्दा बढी'                  : S.onboardingDistanceGt10;
  String get onboardingAreaUrban    => _ne ? 'शहरी'                               : S.onboardingAreaUrban;
  String get onboardingAreaUrbanSub => _ne ? 'सहरी क्षेत्र'                       : S.onboardingAreaUrbanSub;
  String get onboardingAreaRural    => _ne ? 'ग्रामीण'                            : S.onboardingAreaRural;
  String get onboardingAreaRuralSub => _ne ? 'गाउँ / सहर बाहिर'                  : S.onboardingAreaRuralSub;
  String get onboardingEnterDistance => _ne ? 'दूरी प्रविष्ट गर्नुहोस्'           : S.onboardingEnterDistance;
  String get onboardingReadyTitle   => _ne ? 'तपाईंको प्रभाव खोजौं'               : S.onboardingReadyTitle;
  String get onboardingReadyBody    => _ne ? 'तपाईंको इको प्रोफाइल तयार छ! अब आफ्नो पहिलो दैनिक चेक-इन जवाफ दिनुहोस् र हेर्नुहोस् तपाईंका छनोटले ग्रहमा कस्तो असर पार्छ।' : S.onboardingReadyBody;
  String get onboarding0DayStreak   => _ne ? '० दिन स्ट्रीक'                      : S.onboarding0DayStreak;

  // ── AI Analysis screen ─────────────────────────────────────────────────────
  String get analysisWeeklyReport  => _ne ? 'साप्ताहिक कार्बन रिपोर्ट'                              : S.analysisWeeklyReport;
  String get analysisNoData        => _ne ? 'अझै डेटा छैन'                                         : S.analysisNoData;
  String get analysisNoDataSub     => _ne ? 'हरिया AI ले तपाईंको कार्बन फुटप्रिन्ट विश्लेषण गर्न पहिलो दैनिक चेक-इन पूरा गर्नुहोस्।' : S.analysisNoDataSub;
  String get analysisStartCheckIn  => _ne ? 'चेक-इन सुरु गर्नुहोस्'                                : S.analysisStartCheckIn;
  String get analysisLoadError     => _ne ? 'डेटा लोड हुन सकेन। इन्टरनेट जाँच गर्नुहोस्।'        : S.analysisLoadError;
  String get analysisAnalysisError => _ne ? 'विश्लेषण लोड हुन सकेन।'                              : S.analysisAnalysisError;
  String get analysisWeeklyImpact  => _ne ? 'साप्ताहिक प्रभाव'                                    : S.analysisWeeklyImpact;
  String get analysisCo2Produced   => _ne ? 'CO₂ उत्पादन'                                         : S.analysisCo2Produced;
  String get analysisCo2Saved      => _ne ? 'CO₂ बचत'                                             : S.analysisCo2Saved;
  String get analysisDaysIn        => _ne ? 'चेक-इन गरिएका दिनहरू'                                : S.analysisDaysIn;
  String get analysisXpEarned      => _ne ? 'XP कमाइयो'                                           : S.analysisXpEarned;
  String get analysisSameLastWeek  => _ne ? 'गत साताको समान'                                      : S.analysisSameLastWeek;
  String get analysisBetterLastWk  => _ne ? '% गत साताभन्दा राम्रो'                               : S.analysisBetterLastWk;
  String get analysisWorseLastWk   => _ne ? '% गत साताभन्दा खराब'                                 : S.analysisWorseLastWk;
  String get analysisCo2Breakdown  => _ne ? 'CO₂ विवरण'                                           : S.analysisCo2Breakdown;
  String get analysisPersonalized  => _ne ? 'व्यक्तिगत सुझावहरू'                                  : S.analysisPersonalized;
  String get analysisLogMoreDays   => _ne ? 'वास्तविक संसारको बचत हेर्न थप दिन लग गर्नुहोस्।'    : S.analysisLogMoreDays;
  String get analysisEquivPrefix   => _ne ? 'तपाईंको '                                             : S.analysisEquivPrefix;
  String get analysisEquivSuffix   => _ne ? ' kg CO₂ यस साता बचत बराबर:'                         : S.analysisEquivSuffix;
  String get analysisPhoneTitle    => _ne ? 'स्मार्टफोन चार्जहरू'                                  : S.analysisPhoneTitle;
  String get analysisPhoneSub      => _ne ? 'तपाईंको CO₂ बचतबाट'                                  : S.analysisPhoneSub;
  String get analysisLedTitle      => _ne ? 'LED बल्ब घण्टाहरू'                                    : S.analysisLedTitle;
  String get analysisLedSub        => _ne ? 'बचाइएको ऊर्जाबाट १० W बल्ब'                          : S.analysisLedSub;
  String get analysisTreeTitle     => _ne ? 'रूख-हप्ता अफसेट'                                      : S.analysisTreeTitle;
  String get analysisTreeSub       => _ne ? 'रूखले CO₂ अवशोषण गर्दै'                              : S.analysisTreeSub;
  String get analysisCarTitle      => _ne ? 'कार किलोमिटर जोगाइयो'                                : S.analysisCarTitle;
  String get analysisCarSub        => _ne ? 'समकक्ष सडक उत्सर्जन अफसेट'                          : S.analysisCarSub;
  String get analysisThinking      => _ne ? 'हरिया AI सोच्दैछ…'                                   : S.analysisThinking;
  String get analysisWriting       => _ne ? 'हरिया AI तपाईंको सन्देश लेख्दैछ…'                   : S.analysisWriting;
  String get analysisDayStreak     => _ne ? 'दिन स्ट्रीक'                                         : S.analysisDayStreak;

  // ── Settings / language switcher ───────────────────────────────────────────
  String get settingsLanguage     => _ne ? 'भाषा'                 : S.settingsLanguage;
  String get settingsLangEnglish  => _ne ? 'English'              : S.settingsLangEnglish;
  String get settingsLangNepali   => _ne ? 'नेपाली'               : S.settingsLangNepali;
  String get settingsEditProfile  => _ne ? 'प्रोफाइल सम्पादन'    : S.settingsEditProfile;
  String get settingsNotifications => _ne ? 'सूचनाहरू'            : S.settingsNotifications;
  String get settingsSignOut      => _ne ? 'साइन आउट'             : S.settingsSignOut;
}
