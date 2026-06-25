import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ne'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Hariyo Vidyalaya'**
  String get appName;

  /// No description provided for @landingSlogan1.
  ///
  /// In en, this message translates to:
  /// **'Your '**
  String get landingSlogan1;

  /// No description provided for @landingActions.
  ///
  /// In en, this message translates to:
  /// **'actions'**
  String get landingActions;

  /// No description provided for @landingSlogan2.
  ///
  /// In en, this message translates to:
  /// **'. Your '**
  String get landingSlogan2;

  /// No description provided for @landingSchool.
  ///
  /// In en, this message translates to:
  /// **'school'**
  String get landingSchool;

  /// No description provided for @landingSlogan3.
  ///
  /// In en, this message translates to:
  /// **'.\nYour '**
  String get landingSlogan3;

  /// No description provided for @landingPlanet.
  ///
  /// In en, this message translates to:
  /// **'planet'**
  String get landingPlanet;

  /// No description provided for @landingSlogan4.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get landingSlogan4;

  /// No description provided for @landingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get landingGetStarted;

  /// No description provided for @landingLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get landingLogIn;

  /// No description provided for @roleSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Who are you?'**
  String get roleSelectTitle;

  /// No description provided for @roleSelectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select your role to continue'**
  String get roleSelectSubtitle;

  /// No description provided for @roleStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get roleStudent;

  /// No description provided for @roleStudentDesc.
  ///
  /// In en, this message translates to:
  /// **'Track your carbon footprint and earn XP'**
  String get roleStudentDesc;

  /// No description provided for @roleTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get roleTeacher;

  /// No description provided for @roleTeacherDesc.
  ///
  /// In en, this message translates to:
  /// **'Monitor your class and share content'**
  String get roleTeacherDesc;

  /// No description provided for @rolePrincipal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get rolePrincipal;

  /// No description provided for @rolePrincipalDesc.
  ///
  /// In en, this message translates to:
  /// **'View school-wide sustainability progress'**
  String get rolePrincipalDesc;

  /// No description provided for @roleContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get roleContinue;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Your Class'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your details to join your eco-warrior class'**
  String get loginSubtitle;

  /// No description provided for @loginNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get loginNameHint;

  /// No description provided for @loginPinHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit PIN Code'**
  String get loginPinHint;

  /// No description provided for @loginClassCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Class Code'**
  String get loginClassCodeHint;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Join Class'**
  String get loginButton;

  /// No description provided for @loginNeedCode.
  ///
  /// In en, this message translates to:
  /// **'Need a class code? Ask your teacher'**
  String get loginNeedCode;

  /// No description provided for @loginWhyJoin.
  ///
  /// In en, this message translates to:
  /// **'Why Join?'**
  String get loginWhyJoin;

  /// No description provided for @loginWhyXp.
  ///
  /// In en, this message translates to:
  /// **'Earn XP'**
  String get loginWhyXp;

  /// No description provided for @loginWhyTrack.
  ///
  /// In en, this message translates to:
  /// **'Track Impact'**
  String get loginWhyTrack;

  /// No description provided for @loginWhyCompete.
  ///
  /// In en, this message translates to:
  /// **'Compete'**
  String get loginWhyCompete;

  /// No description provided for @loginWhyHabits.
  ///
  /// In en, this message translates to:
  /// **'Build Habits'**
  String get loginWhyHabits;

  /// No description provided for @loginTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher Login'**
  String get loginTeacherTitle;

  /// No description provided for @loginTeacherEmail.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get loginTeacherEmail;

  /// No description provided for @loginTeacherPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginTeacherPassword;

  /// No description provided for @loginTeacherButton.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginTeacherButton;

  /// No description provided for @loginStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Student Login'**
  String get loginStudentTitle;

  /// No description provided for @loginPrincipalTitle.
  ///
  /// In en, this message translates to:
  /// **'Principal Login'**
  String get loginPrincipalTitle;

  /// No description provided for @loginStudentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your class code and credentials'**
  String get loginStudentSubtitle;

  /// No description provided for @loginStaffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your username and PIN'**
  String get loginStaffSubtitle;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Eco Profile Setup'**
  String get onboardingTitle;

  /// No description provided for @onboardingStreak.
  ///
  /// In en, this message translates to:
  /// **'Day Streak'**
  String get onboardingStreak;

  /// No description provided for @onboardingStep1.
  ///
  /// In en, this message translates to:
  /// **'About You'**
  String get onboardingStep1;

  /// No description provided for @onboardingStep2.
  ///
  /// In en, this message translates to:
  /// **'School Journey'**
  String get onboardingStep2;

  /// No description provided for @onboardingStep3.
  ///
  /// In en, this message translates to:
  /// **'Home Energy'**
  String get onboardingStep3;

  /// No description provided for @onboardingStep4.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get onboardingStep4;

  /// No description provided for @onboardingStep5.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get onboardingStep5;

  /// No description provided for @onboardingGrade.
  ///
  /// In en, this message translates to:
  /// **'Which grade are you in?'**
  String get onboardingGrade;

  /// No description provided for @onboardingAge.
  ///
  /// In en, this message translates to:
  /// **'What is your age?'**
  String get onboardingAge;

  /// No description provided for @onboardingDistance.
  ///
  /// In en, this message translates to:
  /// **'How far is your home from school?'**
  String get onboardingDistance;

  /// No description provided for @onboardingTransport.
  ///
  /// In en, this message translates to:
  /// **'How do you usually get to school?'**
  String get onboardingTransport;

  /// No description provided for @onboardingEnergyType.
  ///
  /// In en, this message translates to:
  /// **'What is your primary energy source at home?'**
  String get onboardingEnergyType;

  /// No description provided for @onboardingCookingFuel.
  ///
  /// In en, this message translates to:
  /// **'What fuel is used for cooking at home?'**
  String get onboardingCookingFuel;

  /// No description provided for @onboardingWaterSource.
  ///
  /// In en, this message translates to:
  /// **'Where does your household water come from?'**
  String get onboardingWaterSource;

  /// No description provided for @onboardingAgriculture.
  ///
  /// In en, this message translates to:
  /// **'Does your family have agricultural land?'**
  String get onboardingAgriculture;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get onboardingFinish;

  /// No description provided for @onboardingDistanceQ.
  ///
  /// In en, this message translates to:
  /// **'How far do you live from school?'**
  String get onboardingDistanceQ;

  /// No description provided for @onboardingAreaQ.
  ///
  /// In en, this message translates to:
  /// **'What area do you live in?'**
  String get onboardingAreaQ;

  /// No description provided for @onboardingDistanceLt1.
  ///
  /// In en, this message translates to:
  /// **'Less than 1 km'**
  String get onboardingDistanceLt1;

  /// No description provided for @onboardingDistance1t3.
  ///
  /// In en, this message translates to:
  /// **'1–3 km'**
  String get onboardingDistance1t3;

  /// No description provided for @onboardingDistance3t5.
  ///
  /// In en, this message translates to:
  /// **'3–5 km'**
  String get onboardingDistance3t5;

  /// No description provided for @onboardingDistance5t10.
  ///
  /// In en, this message translates to:
  /// **'5–10 km'**
  String get onboardingDistance5t10;

  /// No description provided for @onboardingDistanceGt10.
  ///
  /// In en, this message translates to:
  /// **'More than 10 km'**
  String get onboardingDistanceGt10;

  /// No description provided for @onboardingAreaUrban.
  ///
  /// In en, this message translates to:
  /// **'Urban'**
  String get onboardingAreaUrban;

  /// No description provided for @onboardingAreaUrbanSub.
  ///
  /// In en, this message translates to:
  /// **'City area'**
  String get onboardingAreaUrbanSub;

  /// No description provided for @onboardingAreaRural.
  ///
  /// In en, this message translates to:
  /// **'Rural'**
  String get onboardingAreaRural;

  /// No description provided for @onboardingAreaRuralSub.
  ///
  /// In en, this message translates to:
  /// **'Village / outside city'**
  String get onboardingAreaRuralSub;

  /// No description provided for @onboardingEnterDistance.
  ///
  /// In en, this message translates to:
  /// **'Enter your distance'**
  String get onboardingEnterDistance;

  /// No description provided for @onboardingReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s find your impact'**
  String get onboardingReadyTitle;

  /// No description provided for @onboardingReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Your eco profile is ready! Now answer your first daily check-in to see how your choices affect the planet.'**
  String get onboardingReadyBody;

  /// No description provided for @onboarding0DayStreak.
  ///
  /// In en, this message translates to:
  /// **'0 Day Streak'**
  String get onboarding0DayStreak;

  /// No description provided for @climateIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Climate Identity'**
  String get climateIdentityTitle;

  /// No description provided for @climateIdentitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Based on your profile, you are a...'**
  String get climateIdentitySubtitle;

  /// No description provided for @climateIdentityBadge.
  ///
  /// In en, this message translates to:
  /// **'New Warrior'**
  String get climateIdentityBadge;

  /// No description provided for @climateIdentityDesc.
  ///
  /// In en, this message translates to:
  /// **'Every legend starts somewhere. You\'re taking your first steps as an eco-warrior!'**
  String get climateIdentityDesc;

  /// No description provided for @climateIdentityXp.
  ///
  /// In en, this message translates to:
  /// **'0 XP to start'**
  String get climateIdentityXp;

  /// No description provided for @climateIdentityButton.
  ///
  /// In en, this message translates to:
  /// **'Start My Journey'**
  String get climateIdentityButton;

  /// No description provided for @dashboardImpact.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Impact'**
  String get dashboardImpact;

  /// No description provided for @dashboardCo2Saved.
  ///
  /// In en, this message translates to:
  /// **'CO₂ Saved'**
  String get dashboardCo2Saved;

  /// No description provided for @dashboardXp.
  ///
  /// In en, this message translates to:
  /// **'XP Points'**
  String get dashboardXp;

  /// No description provided for @dashboardStreak.
  ///
  /// In en, this message translates to:
  /// **'Day Streak'**
  String get dashboardStreak;

  /// No description provided for @dashboardBadge.
  ///
  /// In en, this message translates to:
  /// **'Current Badge'**
  String get dashboardBadge;

  /// No description provided for @dashboardQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get dashboardQuickActions;

  /// No description provided for @dashboardCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Daily Check-in'**
  String get dashboardCheckIn;

  /// No description provided for @dashboardQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz Yourself'**
  String get dashboardQuiz;

  /// No description provided for @dashboardRanking.
  ///
  /// In en, this message translates to:
  /// **'Class Ranking'**
  String get dashboardRanking;

  /// No description provided for @dashboardProfile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get dashboardProfile;

  /// No description provided for @dashboardScore.
  ///
  /// In en, this message translates to:
  /// **'Sustainability Score'**
  String get dashboardScore;

  /// No description provided for @dashboardWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly Emission Savings'**
  String get dashboardWeekly;

  /// No description provided for @dashboardChallenge.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Challenge'**
  String get dashboardChallenge;

  /// No description provided for @dashboardChallengeXp.
  ///
  /// In en, this message translates to:
  /// **'+20 XP'**
  String get dashboardChallengeXp;

  /// No description provided for @dashboardStartNow.
  ///
  /// In en, this message translates to:
  /// **'Start Now'**
  String get dashboardStartNow;

  /// No description provided for @dashboardChallengeEarn.
  ///
  /// In en, this message translates to:
  /// **'Complete this to earn'**
  String get dashboardChallengeEarn;

  /// No description provided for @profileMyJourney.
  ///
  /// In en, this message translates to:
  /// **'My Journey'**
  String get profileMyJourney;

  /// No description provided for @profileXpToReach.
  ///
  /// In en, this message translates to:
  /// **'XP to reach'**
  String get profileXpToReach;

  /// No description provided for @profileMaxLevel.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the highest level!'**
  String get profileMaxLevel;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'HOME'**
  String get navHome;

  /// No description provided for @navCheckIn.
  ///
  /// In en, this message translates to:
  /// **'CHECK-IN'**
  String get navCheckIn;

  /// No description provided for @navAnalysis.
  ///
  /// In en, this message translates to:
  /// **'ANALYSIS'**
  String get navAnalysis;

  /// No description provided for @navClass.
  ///
  /// In en, this message translates to:
  /// **'CLASS'**
  String get navClass;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'LEARN'**
  String get navLearn;

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Check-in'**
  String get checkInTitle;

  /// No description provided for @checkInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SMALL ACTIONS TODAY, BIG IMPACT TOMORROW!'**
  String get checkInSubtitle;

  /// No description provided for @checkInHero.
  ///
  /// In en, this message translates to:
  /// **'Great job!'**
  String get checkInHero;

  /// No description provided for @checkInHeroSub.
  ///
  /// In en, this message translates to:
  /// **'Answer all questions to see your impact for today.'**
  String get checkInHeroSub;

  /// No description provided for @checkInEarnXp.
  ///
  /// In en, this message translates to:
  /// **'Earn XP'**
  String get checkInEarnXp;

  /// No description provided for @checkInEarnXpSub.
  ///
  /// In en, this message translates to:
  /// **'Answer daily to earn more'**
  String get checkInEarnXpSub;

  /// No description provided for @checkInTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get checkInTravel;

  /// No description provided for @checkInFood.
  ///
  /// In en, this message translates to:
  /// **'Food & Water'**
  String get checkInFood;

  /// No description provided for @checkInWaste.
  ///
  /// In en, this message translates to:
  /// **'Waste'**
  String get checkInWaste;

  /// No description provided for @checkInEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get checkInEnergy;

  /// No description provided for @checkInQ1Travel.
  ///
  /// In en, this message translates to:
  /// **'How did you travel to school today?'**
  String get checkInQ1Travel;

  /// No description provided for @checkInQ2Travel.
  ///
  /// In en, this message translates to:
  /// **'How are you getting home today?'**
  String get checkInQ2Travel;

  /// No description provided for @checkInQ1Food.
  ///
  /// In en, this message translates to:
  /// **'What did you eat for lunch today?'**
  String get checkInQ1Food;

  /// No description provided for @checkInFoodHomeCook.
  ///
  /// In en, this message translates to:
  /// **'Home-cooked meal'**
  String get checkInFoodHomeCook;

  /// No description provided for @checkInFoodCanteen.
  ///
  /// In en, this message translates to:
  /// **'Canteen / school meal'**
  String get checkInFoodCanteen;

  /// No description provided for @checkInFoodPackaged.
  ///
  /// In en, this message translates to:
  /// **'Packaged Food'**
  String get checkInFoodPackaged;

  /// No description provided for @checkInFoodSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped Lunch'**
  String get checkInFoodSkipped;

  /// No description provided for @checkInQ2Food.
  ///
  /// In en, this message translates to:
  /// **'Did your meal include any of these?'**
  String get checkInQ2Food;

  /// No description provided for @checkInFoodChicken.
  ///
  /// In en, this message translates to:
  /// **'Chicken / meat'**
  String get checkInFoodChicken;

  /// No description provided for @checkInFoodEgg.
  ///
  /// In en, this message translates to:
  /// **'Egg'**
  String get checkInFoodEgg;

  /// No description provided for @checkInFoodDairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get checkInFoodDairy;

  /// No description provided for @checkInFoodVeg.
  ///
  /// In en, this message translates to:
  /// **'Just vegetables'**
  String get checkInFoodVeg;

  /// No description provided for @checkInQ3Food.
  ///
  /// In en, this message translates to:
  /// **'How much did you leave on your plate?'**
  String get checkInQ3Food;

  /// No description provided for @checkInFoodFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished it all'**
  String get checkInFoodFinished;

  /// No description provided for @checkInFoodSmallBit.
  ///
  /// In en, this message translates to:
  /// **'Small bit (~10%)'**
  String get checkInFoodSmallBit;

  /// No description provided for @checkInFoodQuiteBit.
  ///
  /// In en, this message translates to:
  /// **'Quite a bit (~30%)'**
  String get checkInFoodQuiteBit;

  /// No description provided for @checkInFoodALot.
  ///
  /// In en, this message translates to:
  /// **'A lot left (~50%)'**
  String get checkInFoodALot;

  /// No description provided for @checkInQ4Food.
  ///
  /// In en, this message translates to:
  /// **'Did you use a reusable bottle today?'**
  String get checkInQ4Food;

  /// No description provided for @checkInQ1Waste.
  ///
  /// In en, this message translates to:
  /// **'What plastic items did you dispose of today?'**
  String get checkInQ1Waste;

  /// No description provided for @checkInWasteSnackPkt.
  ///
  /// In en, this message translates to:
  /// **'Snack packet'**
  String get checkInWasteSnackPkt;

  /// No description provided for @checkInWastePlasticBottle.
  ///
  /// In en, this message translates to:
  /// **'Plastic bottle'**
  String get checkInWastePlasticBottle;

  /// No description provided for @checkInWasteTissuesPaper.
  ///
  /// In en, this message translates to:
  /// **'Tissues / paper sheets'**
  String get checkInWasteTissuesPaper;

  /// No description provided for @checkInQ2Waste.
  ///
  /// In en, this message translates to:
  /// **'What paper items did you use today?'**
  String get checkInQ2Waste;

  /// No description provided for @checkInQ3Waste.
  ///
  /// In en, this message translates to:
  /// **'How much waste did you throw away today overall?'**
  String get checkInQ3Waste;

  /// No description provided for @checkInWasteNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get checkInWasteNone;

  /// No description provided for @checkInWasteLittle.
  ///
  /// In en, this message translates to:
  /// **'A Little'**
  String get checkInWasteLittle;

  /// No description provided for @checkInWasteLot.
  ///
  /// In en, this message translates to:
  /// **'A Lot'**
  String get checkInWasteLot;

  /// No description provided for @checkInQ4Waste.
  ///
  /// In en, this message translates to:
  /// **'How did you dispose of your waste?'**
  String get checkInQ4Waste;

  /// No description provided for @checkInWasteSortedBin.
  ///
  /// In en, this message translates to:
  /// **'Sorted / recycling bin'**
  String get checkInWasteSortedBin;

  /// No description provided for @checkInWasteMixedBin.
  ///
  /// In en, this message translates to:
  /// **'Mixed bin'**
  String get checkInWasteMixedBin;

  /// No description provided for @checkInWasteLeftAround.
  ///
  /// In en, this message translates to:
  /// **'Left it around'**
  String get checkInWasteLeftAround;

  /// No description provided for @checkInQ10Energy.
  ///
  /// In en, this message translates to:
  /// **'How many periods were the lights left on in an empty room today?'**
  String get checkInQ10Energy;

  /// No description provided for @checkInQ11Energy.
  ///
  /// In en, this message translates to:
  /// **'How many periods were the fans left on in an empty room today?'**
  String get checkInQ11Energy;

  /// No description provided for @checkInQ12Energy.
  ///
  /// In en, this message translates to:
  /// **'How many periods was the projector left on when not in use today?'**
  String get checkInQ12Energy;

  /// No description provided for @checkInEnergyPeriodsHint.
  ///
  /// In en, this message translates to:
  /// **'45 min each'**
  String get checkInEnergyPeriodsHint;

  /// No description provided for @checkInEnergyNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get checkInEnergyNotSure;

  /// No description provided for @checkInEnergyNotLeftOn.
  ///
  /// In en, this message translates to:
  /// **'Not left on'**
  String get checkInEnergyNotLeftOn;

  /// No description provided for @checkInWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get checkInWalk;

  /// No description provided for @checkInBicycle.
  ///
  /// In en, this message translates to:
  /// **'Bicycle'**
  String get checkInBicycle;

  /// No description provided for @checkInTempo.
  ///
  /// In en, this message translates to:
  /// **'Safa Tempo'**
  String get checkInTempo;

  /// No description provided for @checkInBus.
  ///
  /// In en, this message translates to:
  /// **'School Bus'**
  String get checkInBus;

  /// No description provided for @checkInMotorbike.
  ///
  /// In en, this message translates to:
  /// **'Motorbike'**
  String get checkInMotorbike;

  /// No description provided for @checkInCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get checkInCar;

  /// No description provided for @checkInYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get checkInYes;

  /// No description provided for @checkInNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get checkInNo;

  /// No description provided for @checkInNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get checkInNext;

  /// No description provided for @checkInSubmit.
  ///
  /// In en, this message translates to:
  /// **'See My Impact'**
  String get checkInSubmit;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Impact'**
  String get resultTitle;

  /// No description provided for @resultCo2Today.
  ///
  /// In en, this message translates to:
  /// **'kg CO₂ today'**
  String get resultCo2Today;

  /// No description provided for @resultXpEarned.
  ///
  /// In en, this message translates to:
  /// **'XP Earned'**
  String get resultXpEarned;

  /// No description provided for @resultStreak.
  ///
  /// In en, this message translates to:
  /// **'Day Streak'**
  String get resultStreak;

  /// No description provided for @resultBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get resultBreakdown;

  /// No description provided for @resultTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get resultTransport;

  /// No description provided for @resultFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get resultFood;

  /// No description provided for @resultWaste.
  ///
  /// In en, this message translates to:
  /// **'Waste'**
  String get resultWaste;

  /// No description provided for @resultShareBtn.
  ///
  /// In en, this message translates to:
  /// **'Share My Impact'**
  String get resultShareBtn;

  /// No description provided for @resultDoneBtn.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get resultDoneBtn;

  /// No description provided for @resultMetaphor1.
  ///
  /// In en, this message translates to:
  /// **'That\'s like planting a tree!'**
  String get resultMetaphor1;

  /// No description provided for @resultMetaphor2.
  ///
  /// In en, this message translates to:
  /// **'Equal to charging 12 phones'**
  String get resultMetaphor2;

  /// No description provided for @resultMetaphor3.
  ///
  /// In en, this message translates to:
  /// **'You saved a tree from 3 days of CO₂!'**
  String get resultMetaphor3;

  /// No description provided for @resultScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Check-In Complete!'**
  String get resultScreenTitle;

  /// No description provided for @resultScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve completed the Carbon Emission Check In'**
  String get resultScreenSubtitle;

  /// No description provided for @viewDashboardButton.
  ///
  /// In en, this message translates to:
  /// **'View Dashboard'**
  String get viewDashboardButton;

  /// No description provided for @impactSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Impact Today'**
  String get impactSectionTitle;

  /// No description provided for @impactSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Because of your choices, you have'**
  String get impactSectionSubtitle;

  /// No description provided for @impactReducedEmissions.
  ///
  /// In en, this message translates to:
  /// **'Reduced\nEmissions'**
  String get impactReducedEmissions;

  /// No description provided for @impactSavedEnergy.
  ///
  /// In en, this message translates to:
  /// **'Saved\nEnergy'**
  String get impactSavedEnergy;

  /// No description provided for @impactConservedWater.
  ///
  /// In en, this message translates to:
  /// **'Conserved\nWater'**
  String get impactConservedWater;

  /// No description provided for @impactWasteAvoided.
  ///
  /// In en, this message translates to:
  /// **'Waste\nAvoided'**
  String get impactWasteAvoided;

  /// No description provided for @impactGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'of greenhouse\ngases avoided'**
  String get impactGreenhouse;

  /// No description provided for @impactEnergyConsumed.
  ///
  /// In en, this message translates to:
  /// **'of energy\nconsumed'**
  String get impactEnergyConsumed;

  /// No description provided for @impactWaterConserved.
  ///
  /// In en, this message translates to:
  /// **'of water\nconserved'**
  String get impactWaterConserved;

  /// No description provided for @impactLandfillPieces.
  ///
  /// In en, this message translates to:
  /// **'pieces out\nof landfill'**
  String get impactLandfillPieces;

  /// No description provided for @toNextLevel.
  ///
  /// In en, this message translates to:
  /// **'to next level'**
  String get toNextLevel;

  /// No description provided for @classTitle.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get classTitle;

  /// No description provided for @classLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get classLeaderboard;

  /// No description provided for @classCarbonImpact.
  ///
  /// In en, this message translates to:
  /// **'Class Carbon Impact'**
  String get classCarbonImpact;

  /// No description provided for @classAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get classAchievements;

  /// No description provided for @classRank.
  ///
  /// In en, this message translates to:
  /// **'Your Rank'**
  String get classRank;

  /// No description provided for @classCheckInRate.
  ///
  /// In en, this message translates to:
  /// **'Check-in Rate'**
  String get classCheckInRate;

  /// No description provided for @classCo2Saved.
  ///
  /// In en, this message translates to:
  /// **'CO₂ Saved This Week'**
  String get classCo2Saved;

  /// No description provided for @classTopStudents.
  ///
  /// In en, this message translates to:
  /// **'Top Students'**
  String get classTopStudents;

  /// No description provided for @learnTitle.
  ///
  /// In en, this message translates to:
  /// **'Climate Learn'**
  String get learnTitle;

  /// No description provided for @learnVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get learnVideos;

  /// No description provided for @learnQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get learnQuizzes;

  /// No description provided for @learnChallenges.
  ///
  /// In en, this message translates to:
  /// **'Eco Challenges'**
  String get learnChallenges;

  /// No description provided for @learnXpReward.
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get learnXpReward;

  /// No description provided for @learnWatchNow.
  ///
  /// In en, this message translates to:
  /// **'Watch Now'**
  String get learnWatchNow;

  /// No description provided for @learnStartQuiz.
  ///
  /// In en, this message translates to:
  /// **'Start Quiz'**
  String get learnStartQuiz;

  /// No description provided for @analysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Carbon Analysis'**
  String get analysisTitle;

  /// No description provided for @analysisAiInsight.
  ///
  /// In en, this message translates to:
  /// **'AI Insight'**
  String get analysisAiInsight;

  /// No description provided for @analysisWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly Trend'**
  String get analysisWeekly;

  /// No description provided for @analysisMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly Average'**
  String get analysisMonthly;

  /// No description provided for @analysisWeeklyReport.
  ///
  /// In en, this message translates to:
  /// **'Weekly carbon report'**
  String get analysisWeeklyReport;

  /// No description provided for @analysisNoData.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get analysisNoData;

  /// No description provided for @analysisNoDataSub.
  ///
  /// In en, this message translates to:
  /// **'Complete your first daily check-in so Hariya AI can analyze your carbon footprint.'**
  String get analysisNoDataSub;

  /// No description provided for @analysisStartCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Start Check-in'**
  String get analysisStartCheckIn;

  /// No description provided for @analysisLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load data. Check your connection.'**
  String get analysisLoadError;

  /// No description provided for @analysisAnalysisError.
  ///
  /// In en, this message translates to:
  /// **'Could not load analysis.'**
  String get analysisAnalysisError;

  /// No description provided for @analysisWeeklyImpact.
  ///
  /// In en, this message translates to:
  /// **'Weekly Impact'**
  String get analysisWeeklyImpact;

  /// No description provided for @analysisCo2Produced.
  ///
  /// In en, this message translates to:
  /// **'CO₂ Produced'**
  String get analysisCo2Produced;

  /// No description provided for @analysisCo2Saved.
  ///
  /// In en, this message translates to:
  /// **'CO₂ Saved'**
  String get analysisCo2Saved;

  /// No description provided for @analysisDaysIn.
  ///
  /// In en, this message translates to:
  /// **'Days Checked In'**
  String get analysisDaysIn;

  /// No description provided for @analysisXpEarned.
  ///
  /// In en, this message translates to:
  /// **'XP Earned'**
  String get analysisXpEarned;

  /// No description provided for @analysisSameLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Same as last week'**
  String get analysisSameLastWeek;

  /// No description provided for @analysisBetterLastWk.
  ///
  /// In en, this message translates to:
  /// **'% better than last week'**
  String get analysisBetterLastWk;

  /// No description provided for @analysisWorseLastWk.
  ///
  /// In en, this message translates to:
  /// **'% worse than last week'**
  String get analysisWorseLastWk;

  /// No description provided for @analysisCo2Breakdown.
  ///
  /// In en, this message translates to:
  /// **'CO₂ Breakdown'**
  String get analysisCo2Breakdown;

  /// No description provided for @analysisPersonalized.
  ///
  /// In en, this message translates to:
  /// **'Personalized Suggestions'**
  String get analysisPersonalized;

  /// No description provided for @analysisLogMoreDays.
  ///
  /// In en, this message translates to:
  /// **'Log more days to see your real-world savings.'**
  String get analysisLogMoreDays;

  /// No description provided for @analysisEquivPrefix.
  ///
  /// In en, this message translates to:
  /// **'Your '**
  String get analysisEquivPrefix;

  /// No description provided for @analysisEquivSuffix.
  ///
  /// In en, this message translates to:
  /// **' kg CO₂ saved this week is equivalent to:'**
  String get analysisEquivSuffix;

  /// No description provided for @analysisPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Smartphone charges'**
  String get analysisPhoneTitle;

  /// No description provided for @analysisPhoneSub.
  ///
  /// In en, this message translates to:
  /// **'powered by your CO₂ savings'**
  String get analysisPhoneSub;

  /// No description provided for @analysisLedTitle.
  ///
  /// In en, this message translates to:
  /// **'LED bulb hours'**
  String get analysisLedTitle;

  /// No description provided for @analysisLedSub.
  ///
  /// In en, this message translates to:
  /// **'10 W bulb running on saved energy'**
  String get analysisLedSub;

  /// No description provided for @analysisTreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Tree-weeks offset'**
  String get analysisTreeTitle;

  /// No description provided for @analysisTreeSub.
  ///
  /// In en, this message translates to:
  /// **'of a tree absorbing CO₂'**
  String get analysisTreeSub;

  /// No description provided for @analysisCarTitle.
  ///
  /// In en, this message translates to:
  /// **'Car kilometres avoided'**
  String get analysisCarTitle;

  /// No description provided for @analysisCarSub.
  ///
  /// In en, this message translates to:
  /// **'equivalent road emissions offset'**
  String get analysisCarSub;

  /// No description provided for @analysisThinking.
  ///
  /// In en, this message translates to:
  /// **'Hariya AI is thinking…'**
  String get analysisThinking;

  /// No description provided for @analysisWriting.
  ///
  /// In en, this message translates to:
  /// **'Hariya AI is writing your message…'**
  String get analysisWriting;

  /// No description provided for @analysisDayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day Streak'**
  String get analysisDayStreak;

  /// No description provided for @teacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Teacher Dashboard'**
  String get teacherTitle;

  /// No description provided for @teacherWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back,'**
  String get teacherWelcome;

  /// No description provided for @teacherClassCode.
  ///
  /// In en, this message translates to:
  /// **'CLASS CODE'**
  String get teacherClassCode;

  /// No description provided for @teacherGenCode.
  ///
  /// In en, this message translates to:
  /// **'Generate New Code'**
  String get teacherGenCode;

  /// No description provided for @teacherShareCode.
  ///
  /// In en, this message translates to:
  /// **'Share Code'**
  String get teacherShareCode;

  /// No description provided for @teacherStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get teacherStudents;

  /// No description provided for @teacherParticipation.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Participation'**
  String get teacherParticipation;

  /// No description provided for @teacherCo2Saved.
  ///
  /// In en, this message translates to:
  /// **'CO₂ Saved This Week'**
  String get teacherCo2Saved;

  /// No description provided for @teacherRanking.
  ///
  /// In en, this message translates to:
  /// **'Out of Classes'**
  String get teacherRanking;

  /// No description provided for @teacherTopStudents.
  ///
  /// In en, this message translates to:
  /// **'Top Improving Students'**
  String get teacherTopStudents;

  /// No description provided for @teacherViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get teacherViewAll;

  /// No description provided for @teacherViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get teacherViewDetails;

  /// No description provided for @teacherNavDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get teacherNavDashboard;

  /// No description provided for @teacherNavContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get teacherNavContent;

  /// No description provided for @teacherNavQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get teacherNavQuizzes;

  /// No description provided for @teacherNavStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get teacherNavStudents;

  /// No description provided for @contentLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Content Library'**
  String get contentLibraryTitle;

  /// No description provided for @contentLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add YouTube videos for your class'**
  String get contentLibrarySubtitle;

  /// No description provided for @uploadedVideosTitle.
  ///
  /// In en, this message translates to:
  /// **'Uploaded Videos'**
  String get uploadedVideosTitle;

  /// No description provided for @noVideosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No videos yet. Add your first one above.'**
  String get noVideosEmpty;

  /// No description provided for @videoAddedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Video added. Students can now watch it.'**
  String get videoAddedSnackbar;

  /// No description provided for @addYoutubeVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Add YouTube Video'**
  String get addYoutubeVideoTitle;

  /// No description provided for @addYoutubeVideoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste a YouTube link for your class'**
  String get addYoutubeVideoSubtitle;

  /// No description provided for @fieldYoutubeUrl.
  ///
  /// In en, this message translates to:
  /// **'YouTube URL (youtube.com or youtu.be)'**
  String get fieldYoutubeUrl;

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Short description (optional)'**
  String get fieldDescription;

  /// No description provided for @fieldVideoCategory.
  ///
  /// In en, this message translates to:
  /// **'Video Category'**
  String get fieldVideoCategory;

  /// No description provided for @hintSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category (optional)'**
  String get hintSelectCategory;

  /// No description provided for @fieldDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration in minutes (optional)'**
  String get fieldDuration;

  /// No description provided for @validationWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get validationWholeNumber;

  /// No description provided for @addVideoButton.
  ///
  /// In en, this message translates to:
  /// **'Add Video'**
  String get addVideoButton;

  /// No description provided for @urlCopiedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'URL copied to clipboard'**
  String get urlCopiedSnackbar;

  /// No description provided for @copyUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get copyUrlLabel;

  /// No description provided for @deleteVideoDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Video'**
  String get deleteVideoDialogTitle;

  /// No description provided for @deleteVideoDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Delete this video? This also removes linked quizzes.'**
  String get deleteVideoDialogContent;

  /// No description provided for @videoUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Video updated successfully.'**
  String get videoUpdatedSnackbar;

  /// No description provided for @editVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Video'**
  String get editVideoTitle;

  /// No description provided for @fieldVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Video Title'**
  String get fieldVideoTitle;

  /// No description provided for @quizBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get quizBadgeLabel;

  /// No description provided for @quizLiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Quiz Live'**
  String get quizLiveBadge;

  /// No description provided for @noQuizBadge.
  ///
  /// In en, this message translates to:
  /// **'No Quiz'**
  String get noQuizBadge;

  /// No description provided for @createQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Quiz'**
  String get createQuizTitle;

  /// No description provided for @createQuizSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a video — AI generates questions from the video itself'**
  String get createQuizSubtitle;

  /// No description provided for @tapVideoToSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap a video below to select it'**
  String get tapVideoToSelect;

  /// No description provided for @generateQuizButton.
  ///
  /// In en, this message translates to:
  /// **'Generate Quiz from Video'**
  String get generateQuizButton;

  /// No description provided for @yourVideosLabel.
  ///
  /// In en, this message translates to:
  /// **'YOUR VIDEOS'**
  String get yourVideosLabel;

  /// No description provided for @noVideosTitleQuiz.
  ///
  /// In en, this message translates to:
  /// **'No videos yet'**
  String get noVideosTitleQuiz;

  /// No description provided for @noVideosQuizSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Go to Content Library and add a YouTube video first.'**
  String get noVideosQuizSubtitle;

  /// No description provided for @quizAlreadyPublished.
  ///
  /// In en, this message translates to:
  /// **'Quiz already published'**
  String get quizAlreadyPublished;

  /// No description provided for @noQuizYet.
  ///
  /// In en, this message translates to:
  /// **'No quiz yet'**
  String get noQuizYet;

  /// No description provided for @generatingQuestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Generating questions…'**
  String get generatingQuestionsLabel;

  /// No description provided for @generatingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watching the video + generating — ~10 seconds'**
  String get generatingSubtitle;

  /// No description provided for @reviewQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Questions'**
  String get reviewQuestionsTitle;

  /// No description provided for @startOverButton.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOverButton;

  /// No description provided for @addCustomQuestionButton.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Question'**
  String get addCustomQuestionButton;

  /// No description provided for @enterQuestionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter question…'**
  String get enterQuestionPlaceholder;

  /// No description provided for @excludeButton.
  ///
  /// In en, this message translates to:
  /// **'Exclude'**
  String get excludeButton;

  /// No description provided for @includeButton.
  ///
  /// In en, this message translates to:
  /// **'Include'**
  String get includeButton;

  /// No description provided for @quizPublishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz Published!'**
  String get quizPublishedTitle;

  /// No description provided for @quizPublishedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Students in your class can now take the quiz and earn XP.'**
  String get quizPublishedSubtitle;

  /// No description provided for @createAnotherQuizButton.
  ///
  /// In en, this message translates to:
  /// **'Create Another Quiz'**
  String get createAnotherQuizButton;

  /// No description provided for @searchStudentsHint.
  ///
  /// In en, this message translates to:
  /// **'Search students...'**
  String get searchStudentsHint;

  /// No description provided for @columnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get columnName;

  /// No description provided for @columnTodayCo2.
  ///
  /// In en, this message translates to:
  /// **'Today\'s CO₂'**
  String get columnTodayCo2;

  /// No description provided for @noStudentsInClass.
  ///
  /// In en, this message translates to:
  /// **'No students in class'**
  String get noStudentsInClass;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noSearchResults;

  /// No description provided for @studentsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get studentsScreenTitle;

  /// No description provided for @activeChallengesTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Challenges'**
  String get activeChallengesTitle;

  /// No description provided for @activeChallengesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add global, individual, or weekly tasks for your class'**
  String get activeChallengesSubtitle;

  /// No description provided for @noChallengesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No challenges yet — tap + to add one'**
  String get noChallengesEmpty;

  /// No description provided for @tapPhotoToView.
  ///
  /// In en, this message translates to:
  /// **'Tap photo to view'**
  String get tapPhotoToView;

  /// No description provided for @couldNotLoadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not load photo'**
  String get couldNotLoadPhoto;

  /// No description provided for @newWeeklyChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'New Weekly Challenge'**
  String get newWeeklyChallengeTitle;

  /// No description provided for @newChallengeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Students in your class will see this challenge in their Learn tab.'**
  String get newChallengeSubtitle;

  /// No description provided for @fieldTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'TITLE'**
  String get fieldTitleLabel;

  /// No description provided for @hintChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'e.g. Walk to school 5 days'**
  String get hintChallengeTitle;

  /// No description provided for @fieldDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'DESCRIPTION (optional)'**
  String get fieldDescriptionLabel;

  /// No description provided for @hintChallengeDescription.
  ///
  /// In en, this message translates to:
  /// **'More details about the challenge…'**
  String get hintChallengeDescription;

  /// No description provided for @fieldXpRewardLabel.
  ///
  /// In en, this message translates to:
  /// **'XP REWARD'**
  String get fieldXpRewardLabel;

  /// No description provided for @createChallengeButton.
  ///
  /// In en, this message translates to:
  /// **'Create Challenge'**
  String get createChallengeButton;

  /// No description provided for @taskVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Verification'**
  String get taskVerificationTitle;

  /// No description provided for @allCaughtUpTitle.
  ///
  /// In en, this message translates to:
  /// **'All caught up!'**
  String get allCaughtUpTitle;

  /// No description provided for @noPendingTasks.
  ///
  /// In en, this message translates to:
  /// **'No pending tasks to review.'**
  String get noPendingTasks;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @teacherPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String teacherPendingCount(int count);

  /// No description provided for @rejectButton.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectButton;

  /// No description provided for @approveButton.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveButton;

  /// No description provided for @principalTitle.
  ///
  /// In en, this message translates to:
  /// **'School Dashboard'**
  String get principalTitle;

  /// No description provided for @principalSchoolCo2.
  ///
  /// In en, this message translates to:
  /// **'School CO₂ This Month'**
  String get principalSchoolCo2;

  /// No description provided for @principalTopClasses.
  ///
  /// In en, this message translates to:
  /// **'Top Performing Classes'**
  String get principalTopClasses;

  /// No description provided for @principalParticipation.
  ///
  /// In en, this message translates to:
  /// **'Overall Participation'**
  String get principalParticipation;

  /// No description provided for @heroKgCo2Today.
  ///
  /// In en, this message translates to:
  /// **'kg CO₂ today'**
  String get heroKgCo2Today;

  /// No description provided for @statTotalClasses.
  ///
  /// In en, this message translates to:
  /// **'Total Classes'**
  String get statTotalClasses;

  /// No description provided for @statTotalStudents.
  ///
  /// In en, this message translates to:
  /// **'Total Students'**
  String get statTotalStudents;

  /// No description provided for @statCheckinRate.
  ///
  /// In en, this message translates to:
  /// **'Check-in Rate'**
  String get statCheckinRate;

  /// No description provided for @statCo2ThisMonth.
  ///
  /// In en, this message translates to:
  /// **'CO₂ This Month'**
  String get statCo2ThisMonth;

  /// No description provided for @topClassesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No class data yet'**
  String get topClassesEmpty;

  /// No description provided for @participationCheckedInToday.
  ///
  /// In en, this message translates to:
  /// **'checked in today'**
  String get participationCheckedInToday;

  /// No description provided for @removeTeacherDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove teacher?'**
  String get removeTeacherDialogTitle;

  /// No description provided for @teachersScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get teachersScreenTitle;

  /// No description provided for @uploadCsvButton.
  ///
  /// In en, this message translates to:
  /// **'Upload CSV'**
  String get uploadCsvButton;

  /// No description provided for @addTeacherButton.
  ///
  /// In en, this message translates to:
  /// **'Add Teacher'**
  String get addTeacherButton;

  /// No description provided for @noTeachersTitle.
  ///
  /// In en, this message translates to:
  /// **'No teachers yet'**
  String get noTeachersTitle;

  /// No description provided for @noTeachersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload a CSV or add a teacher manually'**
  String get noTeachersSubtitle;

  /// No description provided for @noClassAssigned.
  ///
  /// In en, this message translates to:
  /// **'No class assigned'**
  String get noClassAssigned;

  /// No description provided for @addTeacherSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Teacher'**
  String get addTeacherSheetTitle;

  /// No description provided for @fieldDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get fieldDisplayName;

  /// No description provided for @hintDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Ram Bahadur Shrestha'**
  String get hintDisplayName;

  /// No description provided for @fieldUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get fieldUsername;

  /// No description provided for @hintUsername.
  ///
  /// In en, this message translates to:
  /// **'teacher1'**
  String get hintUsername;

  /// No description provided for @fieldPin.
  ///
  /// In en, this message translates to:
  /// **'PIN (6 digits)'**
  String get fieldPin;

  /// No description provided for @fieldAssignToClass.
  ///
  /// In en, this message translates to:
  /// **'Assign to Class'**
  String get fieldAssignToClass;

  /// No description provided for @fieldNewClassName.
  ///
  /// In en, this message translates to:
  /// **'New Class Name'**
  String get fieldNewClassName;

  /// No description provided for @hintNewClassName.
  ///
  /// In en, this message translates to:
  /// **'Class 10A'**
  String get hintNewClassName;

  /// No description provided for @createTeacherButton.
  ///
  /// In en, this message translates to:
  /// **'Create Teacher'**
  String get createTeacherButton;

  /// No description provided for @editTeacherSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Teacher'**
  String get editTeacherSheetTitle;

  /// No description provided for @hintFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get hintFullName;

  /// No description provided for @fieldAssignedClass.
  ///
  /// In en, this message translates to:
  /// **'Assigned Class'**
  String get fieldAssignedClass;

  /// No description provided for @dropdownNoClass.
  ///
  /// In en, this message translates to:
  /// **'No class — assign later'**
  String get dropdownNoClass;

  /// No description provided for @dropdownCreateNewClass.
  ///
  /// In en, this message translates to:
  /// **'+ Create new class'**
  String get dropdownCreateNewClass;

  /// No description provided for @generateReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate Report'**
  String get generateReportTitle;

  /// No description provided for @generateReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure your report settings'**
  String get generateReportSubtitle;

  /// No description provided for @reportingPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Reporting Period'**
  String get reportingPeriodTitle;

  /// No description provided for @sectionsToIncludeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sections to Include'**
  String get sectionsToIncludeTitle;

  /// No description provided for @sectionInternalUseHint.
  ///
  /// In en, this message translates to:
  /// **'Recommended for internal use'**
  String get sectionInternalUseHint;

  /// No description provided for @generateReportButton.
  ///
  /// In en, this message translates to:
  /// **'Generate Report'**
  String get generateReportButton;

  /// No description provided for @selectAtLeastOneSection.
  ///
  /// In en, this message translates to:
  /// **'Select at least one section'**
  String get selectAtLeastOneSection;

  /// No description provided for @reportPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Preview'**
  String get reportPreviewTitle;

  /// No description provided for @proceedToExportButton.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Export'**
  String get proceedToExportButton;

  /// No description provided for @noDataForPeriod.
  ///
  /// In en, this message translates to:
  /// **'No data available for this period.'**
  String get noDataForPeriod;

  /// No description provided for @exportOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Options'**
  String get exportOptionsTitle;

  /// No description provided for @exportOptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how to share this report'**
  String get exportOptionsSubtitle;

  /// No description provided for @exportDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get exportDownloadPdf;

  /// No description provided for @exportPdfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A4 portrait, school-branded layout'**
  String get exportPdfSubtitle;

  /// No description provided for @pdfComingSoon.
  ///
  /// In en, this message translates to:
  /// **'PDF export coming soon'**
  String get pdfComingSoon;

  /// No description provided for @exportCopySummary.
  ///
  /// In en, this message translates to:
  /// **'Copy Summary'**
  String get exportCopySummary;

  /// No description provided for @exportCopySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plain text copied to clipboard'**
  String get exportCopySubtitle;

  /// No description provided for @exportShareLink.
  ///
  /// In en, this message translates to:
  /// **'Share Link'**
  String get exportShareLink;

  /// No description provided for @exportShareLinkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read-only link to this report'**
  String get exportShareLinkSubtitle;

  /// No description provided for @shareLinkComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Share link coming soon'**
  String get shareLinkComingSoon;

  /// No description provided for @reportSubheading.
  ///
  /// In en, this message translates to:
  /// **'Sustainability Performance Report'**
  String get reportSubheading;

  /// No description provided for @metricTotalStudents.
  ///
  /// In en, this message translates to:
  /// **'Total Students'**
  String get metricTotalStudents;

  /// No description provided for @metricCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked In'**
  String get metricCheckedIn;

  /// No description provided for @metricTotalClasses.
  ///
  /// In en, this message translates to:
  /// **'Total Classes'**
  String get metricTotalClasses;

  /// No description provided for @metricSurveyRate.
  ///
  /// In en, this message translates to:
  /// **'Survey Rate'**
  String get metricSurveyRate;

  /// No description provided for @metricSchoolTotalToday.
  ///
  /// In en, this message translates to:
  /// **'School Total (today)'**
  String get metricSchoolTotalToday;

  /// No description provided for @metricAvgPerStudent.
  ///
  /// In en, this message translates to:
  /// **'Avg Per Student'**
  String get metricAvgPerStudent;

  /// No description provided for @metricBaseline.
  ///
  /// In en, this message translates to:
  /// **'Worst-case Baseline'**
  String get metricBaseline;

  /// No description provided for @metricEstimatedReduction.
  ///
  /// In en, this message translates to:
  /// **'Estimated Reduction'**
  String get metricEstimatedReduction;

  /// No description provided for @emissionBreakdownLabel.
  ///
  /// In en, this message translates to:
  /// **'Emission Source Breakdown (estimated)'**
  String get emissionBreakdownLabel;

  /// No description provided for @activeRecommendationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Recommendations'**
  String get activeRecommendationsTitle;

  /// No description provided for @previousActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Previous Actions'**
  String get previousActionsTitle;

  /// No description provided for @noActionsLogged.
  ///
  /// In en, this message translates to:
  /// **'No actions logged yet for this period.'**
  String get noActionsLogged;

  /// No description provided for @bulkUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload Teachers'**
  String get bulkUploadTitle;

  /// No description provided for @howItWorksTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorksTitle;

  /// No description provided for @bulkStep1.
  ///
  /// In en, this message translates to:
  /// **'Prepare a CSV file with teacher information'**
  String get bulkStep1;

  /// No description provided for @bulkStep2.
  ///
  /// In en, this message translates to:
  /// **'Upload the file — we will show a preview first'**
  String get bulkStep2;

  /// No description provided for @bulkStep3.
  ///
  /// In en, this message translates to:
  /// **'Confirm to create all accounts at once'**
  String get bulkStep3;

  /// No description provided for @csvFormatTitle.
  ///
  /// In en, this message translates to:
  /// **'Required CSV format'**
  String get csvFormatTitle;

  /// No description provided for @hintPinDigits.
  ///
  /// In en, this message translates to:
  /// **'PIN must be exactly 6 digits'**
  String get hintPinDigits;

  /// No description provided for @hintClassName.
  ///
  /// In en, this message translates to:
  /// **'class_name must match an existing class in your school'**
  String get hintClassName;

  /// No description provided for @hintHeaderRow.
  ///
  /// In en, this message translates to:
  /// **'Header row is optional but recommended'**
  String get hintHeaderRow;

  /// No description provided for @pickCsvButton.
  ///
  /// In en, this message translates to:
  /// **'Pick CSV File'**
  String get pickCsvButton;

  /// No description provided for @creatingAccountsLabel.
  ///
  /// In en, this message translates to:
  /// **'Creating teacher accounts…'**
  String get creatingAccountsLabel;

  /// No description provided for @doNotCloseApp.
  ///
  /// In en, this message translates to:
  /// **'Do not close the app'**
  String get doNotCloseApp;

  /// No description provided for @aiAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Analysis'**
  String get aiAnalysisTitle;

  /// No description provided for @aiAnalysisSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your weekly impact, powered by AI'**
  String get aiAnalysisSubtitle;

  /// No description provided for @aiGreetingPrefix.
  ///
  /// In en, this message translates to:
  /// **'Great job, '**
  String get aiGreetingPrefix;

  /// No description provided for @aiGreetingSubtext.
  ///
  /// In en, this message translates to:
  /// **'Your actions this week are creating real change.'**
  String get aiGreetingSubtext;

  /// No description provided for @aiGreetingXpLabel.
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK YOU EARNED'**
  String get aiGreetingXpLabel;

  /// No description provided for @aiGreetingXpCaption.
  ///
  /// In en, this message translates to:
  /// **'Keep going! You\'re growing your impact and your XP.'**
  String get aiGreetingXpCaption;

  /// No description provided for @aiWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Weekly Impact Overview'**
  String get aiWeeklyTitle;

  /// No description provided for @aiStatCarbonLabel.
  ///
  /// In en, this message translates to:
  /// **'Carbon Saved'**
  String get aiStatCarbonLabel;

  /// No description provided for @aiStatCarbonUnit.
  ///
  /// In en, this message translates to:
  /// **'kg CO₂e'**
  String get aiStatCarbonUnit;

  /// No description provided for @aiStatEnergyLabel.
  ///
  /// In en, this message translates to:
  /// **'Energy Saved'**
  String get aiStatEnergyLabel;

  /// No description provided for @aiStatEnergyUnit.
  ///
  /// In en, this message translates to:
  /// **'kWh'**
  String get aiStatEnergyUnit;

  /// No description provided for @aiStatWaterLabel.
  ///
  /// In en, this message translates to:
  /// **'Water Saved'**
  String get aiStatWaterLabel;

  /// No description provided for @aiStatWaterUnit.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get aiStatWaterUnit;

  /// No description provided for @aiStatWasteLabel.
  ///
  /// In en, this message translates to:
  /// **'Waste Avoided'**
  String get aiStatWasteLabel;

  /// No description provided for @aiStatWasteUnit.
  ///
  /// In en, this message translates to:
  /// **'kg CO₂e'**
  String get aiStatWasteUnit;

  /// No description provided for @aiStatEnergyCap.
  ///
  /// In en, this message translates to:
  /// **'Green transport'**
  String get aiStatEnergyCap;

  /// No description provided for @aiStatWaterCap.
  ///
  /// In en, this message translates to:
  /// **'Not tracked yet'**
  String get aiStatWaterCap;

  /// No description provided for @aiStatWasteCap.
  ///
  /// In en, this message translates to:
  /// **'vs daily baseline'**
  String get aiStatWasteCap;

  /// No description provided for @aiDataBannerPrefix.
  ///
  /// In en, this message translates to:
  /// **'Complete '**
  String get aiDataBannerPrefix;

  /// No description provided for @aiDataBannerSuffix.
  ///
  /// In en, this message translates to:
  /// **' more check-in(s) for even more accurate insights'**
  String get aiDataBannerSuffix;

  /// No description provided for @aiRealWorldTitle.
  ///
  /// In en, this message translates to:
  /// **'Real World Impact'**
  String get aiRealWorldTitle;

  /// No description provided for @aiRealWorldSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Here\'s what you made possible this week!'**
  String get aiRealWorldSubtitle;

  /// No description provided for @aiPhonePrefix.
  ///
  /// In en, this message translates to:
  /// **'Saved enough to charge a '**
  String get aiPhonePrefix;

  /// No description provided for @aiPhoneBold.
  ///
  /// In en, this message translates to:
  /// **'smartphone'**
  String get aiPhoneBold;

  /// No description provided for @aiPhoneSuffix.
  ///
  /// In en, this message translates to:
  /// **' times'**
  String get aiPhoneSuffix;

  /// No description provided for @aiLedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Powered a '**
  String get aiLedPrefix;

  /// No description provided for @aiLedBold.
  ///
  /// In en, this message translates to:
  /// **'LED bulb'**
  String get aiLedBold;

  /// No description provided for @aiLedSuffix.
  ///
  /// In en, this message translates to:
  /// **' hours'**
  String get aiLedSuffix;

  /// No description provided for @aiTreePrefix.
  ///
  /// In en, this message translates to:
  /// **'Equivalent to '**
  String get aiTreePrefix;

  /// No description provided for @aiTreeBold.
  ///
  /// In en, this message translates to:
  /// **'growing a tree'**
  String get aiTreeBold;

  /// No description provided for @aiTreeSuffix.
  ///
  /// In en, this message translates to:
  /// **' for a week'**
  String get aiTreeSuffix;

  /// No description provided for @aiCarPrefix.
  ///
  /// In en, this message translates to:
  /// **'Avoided driving a car '**
  String get aiCarPrefix;

  /// No description provided for @aiCarBold.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get aiCarBold;

  /// No description provided for @aiCarSuffix.
  ///
  /// In en, this message translates to:
  /// **''**
  String get aiCarSuffix;

  /// No description provided for @aiRankBetterPrefix.
  ///
  /// In en, this message translates to:
  /// **'You\'re doing better than '**
  String get aiRankBetterPrefix;

  /// No description provided for @aiRankBetterSuffix.
  ///
  /// In en, this message translates to:
  /// **'% of your classmates!'**
  String get aiRankBetterSuffix;

  /// No description provided for @aiRankLabel.
  ///
  /// In en, this message translates to:
  /// **'YOUR RANK'**
  String get aiRankLabel;

  /// No description provided for @aiRankTopPrefix.
  ///
  /// In en, this message translates to:
  /// **'Top '**
  String get aiRankTopPrefix;

  /// No description provided for @aiRankTopSuffix.
  ///
  /// In en, this message translates to:
  /// **'%'**
  String get aiRankTopSuffix;

  /// No description provided for @aiInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Insights & Suggestions'**
  String get aiInsightsTitle;

  /// No description provided for @aiInsightsLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Suggests'**
  String get aiInsightsLabel;

  /// No description provided for @aiPotentialTitle.
  ///
  /// In en, this message translates to:
  /// **'Potential Weekly Impact'**
  String get aiPotentialTitle;

  /// No description provided for @aiPotentialSubtitle.
  ///
  /// In en, this message translates to:
  /// **'If you follow these suggestions:'**
  String get aiPotentialSubtitle;

  /// No description provided for @aiPotentialCo2.
  ///
  /// In en, this message translates to:
  /// **'CO₂'**
  String get aiPotentialCo2;

  /// No description provided for @aiPotentialEnergy.
  ///
  /// In en, this message translates to:
  /// **'ENERGY'**
  String get aiPotentialEnergy;

  /// No description provided for @aiPotentialWater.
  ///
  /// In en, this message translates to:
  /// **'WATER'**
  String get aiPotentialWater;

  /// No description provided for @aiPotentialNa.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get aiPotentialNa;

  /// No description provided for @aiClosingHeading.
  ///
  /// In en, this message translates to:
  /// **'Every small action you take creates a big ripple effect.'**
  String get aiClosingHeading;

  /// No description provided for @aiClosingSubtext.
  ///
  /// In en, this message translates to:
  /// **'Students like you are the reason our planet has a better tomorrow.'**
  String get aiClosingSubtext;

  /// No description provided for @aiClosingButton.
  ///
  /// In en, this message translates to:
  /// **'You\'re making a difference!'**
  String get aiClosingButton;

  /// No description provided for @aiClosingCaption.
  ///
  /// In en, this message translates to:
  /// **'KEEP GOING, KEEP GROWING!'**
  String get aiClosingCaption;

  /// No description provided for @aiChangeUp.
  ///
  /// In en, this message translates to:
  /// **'↑ vs last week'**
  String get aiChangeUp;

  /// No description provided for @aiChangeDown.
  ///
  /// In en, this message translates to:
  /// **'↓ vs last week'**
  String get aiChangeDown;

  /// No description provided for @aiChangeNone.
  ///
  /// In en, this message translates to:
  /// **'First week'**
  String get aiChangeNone;

  /// No description provided for @commonKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get commonKg;

  /// No description provided for @commonXp.
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get commonXp;

  /// No description provided for @commonDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get commonDays;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonError;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get commonLogOut;

  /// No description provided for @commonLogOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get commonLogOutConfirm;

  /// No description provided for @commonGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get commonGoodMorning;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get commonChange;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get commonExport;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLangEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLangEnglish;

  /// No description provided for @settingsLangNepali.
  ///
  /// In en, this message translates to:
  /// **'नेपाली'**
  String get settingsLangNepali;

  /// No description provided for @settingsEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get settingsEditProfile;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get settingsSignOut;

  /// No description provided for @noQuestionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No questions available yet.'**
  String get noQuestionsAvailable;

  /// No description provided for @seeResultsButton.
  ///
  /// In en, this message translates to:
  /// **'See Results'**
  String get seeResultsButton;

  /// No description provided for @nextQuestionButton.
  ///
  /// In en, this message translates to:
  /// **'Next Question'**
  String get nextQuestionButton;

  /// No description provided for @submitAnswerButton.
  ///
  /// In en, this message translates to:
  /// **'Submit Answer'**
  String get submitAnswerButton;

  /// No description provided for @perfectScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Perfect Score!'**
  String get perfectScoreTitle;

  /// No description provided for @quizCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz Complete!'**
  String get quizCompleteTitle;

  /// No description provided for @keepPractisingLabel.
  ///
  /// In en, this message translates to:
  /// **'Keep practising to earn more'**
  String get keepPractisingLabel;

  /// No description provided for @backToLearnButton.
  ///
  /// In en, this message translates to:
  /// **'Back to Learn'**
  String get backToLearnButton;

  /// No description provided for @quizCorrectOf.
  ///
  /// In en, this message translates to:
  /// **'{correct} out of {total} correct'**
  String quizCorrectOf(int correct, int total);

  /// No description provided for @quizPerfectBonus.
  ///
  /// In en, this message translates to:
  /// **'Includes +{xp} perfect score bonus!'**
  String quizPerfectBonus(int xp);

  /// No description provided for @couldNotOpenYoutube.
  ///
  /// In en, this message translates to:
  /// **'Could not open YouTube.'**
  String get couldNotOpenYoutube;

  /// No description provided for @videoNotAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Video not available in-app'**
  String get videoNotAvailableTitle;

  /// No description provided for @videoEmbedDisabledBody.
  ///
  /// In en, this message translates to:
  /// **'This video\'s owner has disabled in-app embedding. Open in YouTube instead.'**
  String get videoEmbedDisabledBody;

  /// No description provided for @openInYoutubeButton.
  ///
  /// In en, this message translates to:
  /// **'Open in YouTube app'**
  String get openInYoutubeButton;

  /// No description provided for @savingLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get savingLabel;

  /// No description provided for @takeQuizButton.
  ///
  /// In en, this message translates to:
  /// **'Take the Quiz to earn XP'**
  String get takeQuizButton;

  /// No description provided for @statXpPoints.
  ///
  /// In en, this message translates to:
  /// **'XP Points'**
  String get statXpPoints;

  /// No description provided for @statDayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day Streak'**
  String get statDayStreak;

  /// No description provided for @statCo2Week.
  ///
  /// In en, this message translates to:
  /// **'CO₂ (7d)'**
  String get statCo2Week;

  /// No description provided for @statBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get statBadges;

  /// No description provided for @levelMax.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get levelMax;

  /// No description provided for @myBadgesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Badges'**
  String get myBadgesTitle;

  /// No description provided for @badgesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load badges'**
  String get badgesLoadError;

  /// No description provided for @badgesEmptyState.
  ///
  /// In en, this message translates to:
  /// **'Complete check-ins to earn badges!'**
  String get badgesEmptyState;

  /// No description provided for @profileInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile Info'**
  String get profileInfoTitle;

  /// No description provided for @profileFieldSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get profileFieldSchool;

  /// No description provided for @profileFieldClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get profileFieldClass;

  /// No description provided for @profileFieldHomeDistance.
  ///
  /// In en, this message translates to:
  /// **'Home Distance'**
  String get profileFieldHomeDistance;

  /// No description provided for @profileFieldEnergyType.
  ///
  /// In en, this message translates to:
  /// **'Energy Type'**
  String get profileFieldEnergyType;

  /// No description provided for @profileFieldCookingFuel.
  ///
  /// In en, this message translates to:
  /// **'Cooking Fuel'**
  String get profileFieldCookingFuel;

  /// No description provided for @weeklyCheckinTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Check-in'**
  String get weeklyCheckinTitle;

  /// No description provided for @weeklyCheckinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track your weekly household impact'**
  String get weeklyCheckinSubtitle;

  /// No description provided for @everyFridayBadge.
  ///
  /// In en, this message translates to:
  /// **'Every Friday'**
  String get everyFridayBadge;

  /// No description provided for @weeklySubmissionsLockMsg.
  ///
  /// In en, this message translates to:
  /// **'Submissions open every Friday. Fill in your answers and come back then!'**
  String get weeklySubmissionsLockMsg;

  /// No description provided for @previousButton.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousButton;

  /// No description provided for @submitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitButton;

  /// No description provided for @nextButton.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextButton;

  /// No description provided for @weeklyFridayBannerDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today!'**
  String get weeklyFridayBannerDueToday;

  /// No description provided for @weeklyFridayBannerPrefix.
  ///
  /// In en, this message translates to:
  /// **'Weekly check-ins are submitted on Fridays.'**
  String get weeklyFridayBannerPrefix;

  /// No description provided for @weeklyCheckinSectionOf.
  ///
  /// In en, this message translates to:
  /// **'Section {current} of {total}'**
  String weeklyCheckinSectionOf(int current, int total);

  /// No description provided for @weeklySectionLaundry.
  ///
  /// In en, this message translates to:
  /// **'Laundry'**
  String get weeklySectionLaundry;

  /// No description provided for @weeklySectionShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping & Consumption'**
  String get weeklySectionShopping;

  /// No description provided for @weeklySectionWaterHeating.
  ///
  /// In en, this message translates to:
  /// **'Water Heating'**
  String get weeklySectionWaterHeating;

  /// No description provided for @weeklySectionElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics & Devices'**
  String get weeklySectionElectronics;

  /// No description provided for @weeklyQ1Label.
  ///
  /// In en, this message translates to:
  /// **'Q1. How many times was laundry washed for you this week?'**
  String get weeklyQ1Label;

  /// No description provided for @weeklyQ2Label.
  ///
  /// In en, this message translates to:
  /// **'Q2. How was most of your laundry washed?'**
  String get weeklyQ2Label;

  /// No description provided for @weeklyQ3Label.
  ///
  /// In en, this message translates to:
  /// **'Q3. Did you or your family buy any new clothing or shoes this week?'**
  String get weeklyQ3Label;

  /// No description provided for @weeklyQ4Label.
  ///
  /// In en, this message translates to:
  /// **'Q4. Did you buy any stationery or school supplies?'**
  String get weeklyQ4Label;

  /// No description provided for @weeklyQ5Label.
  ///
  /// In en, this message translates to:
  /// **'Q5. Did you or your family buy any new electronics or gadgets?'**
  String get weeklyQ5Label;

  /// No description provided for @weeklyQ6Label.
  ///
  /// In en, this message translates to:
  /// **'Q6. Did you or your family buy packaged toiletries or cleaning products?'**
  String get weeklyQ6Label;

  /// No description provided for @weeklyQ7Label.
  ///
  /// In en, this message translates to:
  /// **'Q7. How many times did you use hot water for showering or bathing?'**
  String get weeklyQ7Label;

  /// No description provided for @weeklyQ8Label.
  ///
  /// In en, this message translates to:
  /// **'Q8. How was the water mostly heated?'**
  String get weeklyQ8Label;

  /// No description provided for @weeklyQ9Label.
  ///
  /// In en, this message translates to:
  /// **'Q9. On average, how many hours per day did you use screens for non-school activities?'**
  String get weeklyQ9Label;

  /// No description provided for @weeklyQ9bLabel.
  ///
  /// In en, this message translates to:
  /// **'Q9b. What was your primary device for screen use?'**
  String get weeklyQ9bLabel;

  /// No description provided for @weeklyQ10Label.
  ///
  /// In en, this message translates to:
  /// **'Q10. How many devices did you leave plugged in and charging overnight?'**
  String get weeklyQ10Label;

  /// No description provided for @weeklyQ11Label.
  ///
  /// In en, this message translates to:
  /// **'Q11. Did you use any of the following at home this week?'**
  String get weeklyQ11Label;

  /// No description provided for @weeklyQ11bLabel.
  ///
  /// In en, this message translates to:
  /// **'Q11b. On average, how many hours per day was it running?'**
  String get weeklyQ11bLabel;

  /// No description provided for @weeklyQ11Hint.
  ///
  /// In en, this message translates to:
  /// **'Select all that apply'**
  String get weeklyQ11Hint;

  /// No description provided for @noResultFound.
  ///
  /// In en, this message translates to:
  /// **'No result found.'**
  String get noResultFound;

  /// No description provided for @backToDashboardButton.
  ///
  /// In en, this message translates to:
  /// **'Back to Dashboard'**
  String get backToDashboardButton;

  /// No description provided for @lowImpactWeek.
  ///
  /// In en, this message translates to:
  /// **'Low impact week!'**
  String get lowImpactWeek;

  /// No description provided for @moderateImpact.
  ///
  /// In en, this message translates to:
  /// **'Moderate impact'**
  String get moderateImpact;

  /// No description provided for @highImpact.
  ///
  /// In en, this message translates to:
  /// **'High impact — room to improve'**
  String get highImpact;

  /// No description provided for @weeklyResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Result'**
  String get weeklyResultTitle;

  /// No description provided for @weeklyResultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'this week from household activities'**
  String get weeklyResultSubtitle;

  /// No description provided for @emissionBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Emission Breakdown'**
  String get emissionBreakdownTitle;

  /// No description provided for @realWorldImpactTitle.
  ///
  /// In en, this message translates to:
  /// **'Real-world Impact'**
  String get realWorldImpactTitle;

  /// No description provided for @tipsToReduceTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips to Reduce'**
  String get tipsToReduceTitle;

  /// No description provided for @weeklyBreakdownLaundry.
  ///
  /// In en, this message translates to:
  /// **'Laundry'**
  String get weeklyBreakdownLaundry;

  /// No description provided for @weeklyBreakdownClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing & Shoes'**
  String get weeklyBreakdownClothing;

  /// No description provided for @weeklyBreakdownStationery.
  ///
  /// In en, this message translates to:
  /// **'Stationery'**
  String get weeklyBreakdownStationery;

  /// No description provided for @weeklyBreakdownElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get weeklyBreakdownElectronics;

  /// No description provided for @weeklyBreakdownToiletries.
  ///
  /// In en, this message translates to:
  /// **'Toiletries'**
  String get weeklyBreakdownToiletries;

  /// No description provided for @weeklyBreakdownWaterHeat.
  ///
  /// In en, this message translates to:
  /// **'Water Heating'**
  String get weeklyBreakdownWaterHeat;

  /// No description provided for @weeklyBreakdownScreens.
  ///
  /// In en, this message translates to:
  /// **'Screen Time'**
  String get weeklyBreakdownScreens;

  /// No description provided for @weeklyBreakdownCharging.
  ///
  /// In en, this message translates to:
  /// **'Overnight Charging'**
  String get weeklyBreakdownCharging;

  /// No description provided for @weeklyBreakdownAppliances.
  ///
  /// In en, this message translates to:
  /// **'Appliances (AC/Heater)'**
  String get weeklyBreakdownAppliances;

  /// No description provided for @weeklyBreakdownAirCon.
  ///
  /// In en, this message translates to:
  /// **'Air conditioner'**
  String get weeklyBreakdownAirCon;

  /// No description provided for @weeklyBreakdownHeater.
  ///
  /// In en, this message translates to:
  /// **'Electric heater'**
  String get weeklyBreakdownHeater;

  /// No description provided for @weeklyBreakdownMicrowave.
  ///
  /// In en, this message translates to:
  /// **'Microwave / oven'**
  String get weeklyBreakdownMicrowave;

  /// No description provided for @weeklyResultKgCo2e.
  ///
  /// In en, this message translates to:
  /// **' kg CO₂e'**
  String get weeklyResultKgCo2e;

  /// No description provided for @impactSmartphoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Like charging a smartphone {n} times'**
  String impactSmartphoneLabel(int n);

  /// No description provided for @impactLedBulbLabel.
  ///
  /// In en, this message translates to:
  /// **'Equivalent to running an LED bulb for {n} hours'**
  String impactLedBulbLabel(int n);

  /// No description provided for @impactCarKmLabel.
  ///
  /// In en, this message translates to:
  /// **'Same as driving a car {n} km'**
  String impactCarKmLabel(num n);

  /// No description provided for @tipClothing.
  ///
  /// In en, this message translates to:
  /// **'Try to buy second-hand clothing or borrow instead of buying new items.'**
  String get tipClothing;

  /// No description provided for @tipScreenTime.
  ///
  /// In en, this message translates to:
  /// **'Reduce screen time or switch to a smaller device to lower energy use.'**
  String get tipScreenTime;

  /// No description provided for @tipWaterHeating.
  ///
  /// In en, this message translates to:
  /// **'Take shorter showers or switch to solar water heating to cut emissions.'**
  String get tipWaterHeating;

  /// No description provided for @tipOvernightCharging.
  ///
  /// In en, this message translates to:
  /// **'Unplug devices once fully charged — overnight charging wastes electricity.'**
  String get tipOvernightCharging;

  /// No description provided for @tipAC.
  ///
  /// In en, this message translates to:
  /// **'Use a fan instead of AC when possible, or set AC to 26°C to save energy.'**
  String get tipAC;

  /// No description provided for @tipLaundry.
  ///
  /// In en, this message translates to:
  /// **'Wash clothes in cold water and air-dry when possible to reduce energy.'**
  String get tipLaundry;

  /// No description provided for @tipGreatWeek.
  ///
  /// In en, this message translates to:
  /// **'Great week! Keep up your low-impact habits.'**
  String get tipGreatWeek;

  /// No description provided for @tipShareHabits.
  ///
  /// In en, this message translates to:
  /// **'Share your eco habits with your family to multiply your impact.'**
  String get tipShareHabits;

  /// No description provided for @dashboardScoreEmpty.
  ///
  /// In en, this message translates to:
  /// **'Complete a check-in to see your scores'**
  String get dashboardScoreEmpty;

  /// No description provided for @dashboardScoreHint.
  ///
  /// In en, this message translates to:
  /// **'Based on last {n} check-ins'**
  String dashboardScoreHint(int n);

  /// No description provided for @dashboardSaved.
  ///
  /// In en, this message translates to:
  /// **'saved'**
  String get dashboardSaved;

  /// No description provided for @dashboardSavingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Complete check-ins to see your savings'**
  String get dashboardSavingsEmpty;

  /// No description provided for @dashboardSavingsHint.
  ///
  /// In en, this message translates to:
  /// **'CO₂ saved vs daily baseline this week'**
  String get dashboardSavingsHint;

  /// No description provided for @dashboardTooltipNoCheckin.
  ///
  /// In en, this message translates to:
  /// **'No check-in'**
  String get dashboardTooltipNoCheckin;

  /// No description provided for @dashboardLegendSaved.
  ///
  /// In en, this message translates to:
  /// **'CO₂ saved'**
  String get dashboardLegendSaved;

  /// No description provided for @dashboardLegendHighEmissions.
  ///
  /// In en, this message translates to:
  /// **'High emissions'**
  String get dashboardLegendHighEmissions;

  /// No description provided for @dashboardLegendNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get dashboardLegendNoData;

  /// No description provided for @dashboardChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Walk or cycle to school'**
  String get dashboardChallengeTitle;

  /// No description provided for @dashboardChallengeDesc.
  ///
  /// In en, this message translates to:
  /// **'Skip the bus just once today and earn bonus XP'**
  String get dashboardChallengeDesc;

  /// No description provided for @dashboardChallengeCompleteSuffix.
  ///
  /// In en, this message translates to:
  /// **'by completing today\'s check-in'**
  String get dashboardChallengeCompleteSuffix;

  /// No description provided for @weeklyCheckinDone.
  ///
  /// In en, this message translates to:
  /// **'Completed this week'**
  String get weeklyCheckinDone;

  /// No description provided for @weeklyCheckinDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get weeklyCheckinDueToday;

  /// No description provided for @weeklyCheckinDescription.
  ///
  /// In en, this message translates to:
  /// **'Track laundry, shopping, water use, and screen time to see your weekly household carbon footprint.'**
  String get weeklyCheckinDescription;

  /// No description provided for @weeklyCheckinViewResult.
  ///
  /// In en, this message translates to:
  /// **'View Result'**
  String get weeklyCheckinViewResult;

  /// No description provided for @weeklyCheckinStart.
  ///
  /// In en, this message translates to:
  /// **'Start Weekly Check-in'**
  String get weeklyCheckinStart;

  /// No description provided for @teacherCopyCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get teacherCopyCodeButton;

  /// No description provided for @teacherCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Class code copied!'**
  String get teacherCodeCopied;

  /// No description provided for @teacherShareCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Share this code with students to join your class'**
  String get teacherShareCodeHint;

  /// No description provided for @teacherCo2Today.
  ///
  /// In en, this message translates to:
  /// **'CO₂ Today'**
  String get teacherCo2Today;

  /// No description provided for @teacherInClass.
  ///
  /// In en, this message translates to:
  /// **'in your class'**
  String get teacherInClass;

  /// No description provided for @teacherThisWeek.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get teacherThisWeek;

  /// No description provided for @teacherClassTotal.
  ///
  /// In en, this message translates to:
  /// **'class total'**
  String get teacherClassTotal;

  /// No description provided for @teacherLoadingParticipation.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get teacherLoadingParticipation;

  /// No description provided for @teacherAllCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'All students have checked in today!'**
  String get teacherAllCheckedIn;

  /// No description provided for @teacherStudentsYetToCheckin.
  ///
  /// In en, this message translates to:
  /// **'{n} student(s) yet to check in today'**
  String teacherStudentsYetToCheckin(int n);

  /// No description provided for @teacherNotCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Not checked in yet'**
  String get teacherNotCheckedIn;

  /// No description provided for @teacherMoreStudents.
  ///
  /// In en, this message translates to:
  /// **'+{n} more students'**
  String teacherMoreStudents(int n);

  /// No description provided for @teacherAllStudentsRanking.
  ///
  /// In en, this message translates to:
  /// **'All Students — XP Ranking'**
  String get teacherAllStudentsRanking;

  /// No description provided for @teacherTopStudentsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Top 5 by XP earned this week'**
  String get teacherTopStudentsThisWeek;

  /// No description provided for @teacherNoActivityThisWeek.
  ///
  /// In en, this message translates to:
  /// **'No activity yet this week'**
  String get teacherNoActivityThisWeek;

  /// No description provided for @analysisSuggestionFallback1.
  ///
  /// In en, this message translates to:
  /// **'Walk or cycle once this week to earn +10 bonus XP.'**
  String get analysisSuggestionFallback1;

  /// No description provided for @analysisSuggestionFallback2.
  ///
  /// In en, this message translates to:
  /// **'Choose a vegetarian meal tomorrow — saves up to 1.5 kg CO₂.'**
  String get analysisSuggestionFallback2;

  /// No description provided for @analysisSuggestionFallback3.
  ///
  /// In en, this message translates to:
  /// **'Bring a reusable bag and bottle to cut your waste score.'**
  String get analysisSuggestionFallback3;

  /// No description provided for @analysisMotivationalFallback.
  ///
  /// In en, this message translates to:
  /// **'Every check-in is a step toward a greener Nepal. Keep going!'**
  String get analysisMotivationalFallback;

  /// No description provided for @analysisHariyaAiBadge.
  ///
  /// In en, this message translates to:
  /// **'Hariya AI'**
  String get analysisHariyaAiBadge;

  /// No description provided for @unitCharges.
  ///
  /// In en, this message translates to:
  /// **'charges'**
  String get unitCharges;

  /// No description provided for @unitHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get unitHours;

  /// No description provided for @unitWeeks.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get unitWeeks;

  /// No description provided for @checkInTravelTitle.
  ///
  /// In en, this message translates to:
  /// **'Travel & Transport'**
  String get checkInTravelTitle;

  /// No description provided for @checkInTravelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start with how you traveled today.'**
  String get checkInTravelSubtitle;

  /// No description provided for @checkInFoodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s look at your meals and water choices.'**
  String get checkInFoodSubtitle;

  /// No description provided for @checkInWasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Waste & Resources'**
  String get checkInWasteTitle;

  /// No description provided for @checkInWasteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s think about how we use and dispose.'**
  String get checkInWasteSubtitle;

  /// No description provided for @checkInEnergyTitle.
  ///
  /// In en, this message translates to:
  /// **'Energy Usage'**
  String get checkInEnergyTitle;

  /// No description provided for @checkInEnergySubtitle.
  ///
  /// In en, this message translates to:
  /// **'How many periods was each item left on in an empty room?'**
  String get checkInEnergySubtitle;

  /// No description provided for @checkInCompletedOf.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} Completed'**
  String checkInCompletedOf(int done, int total);

  /// No description provided for @checkInPeriod1.
  ///
  /// In en, this message translates to:
  /// **'1 period'**
  String get checkInPeriod1;

  /// No description provided for @checkInPeriodN.
  ///
  /// In en, this message translates to:
  /// **'{n} periods'**
  String checkInPeriodN(int n);

  /// No description provided for @checkInDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re done for today!'**
  String get checkInDoneTitle;

  /// No description provided for @checkInDoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already submitted your daily check-in. Come back tomorrow to keep your streak going!'**
  String get checkInDoneSubtitle;

  /// No description provided for @classStudentsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} Students'**
  String classStudentsCount(int n);

  /// No description provided for @classYourClass.
  ///
  /// In en, this message translates to:
  /// **'Your Class'**
  String get classYourClass;

  /// No description provided for @classThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get classThisWeek;

  /// No description provided for @classCo2ThisWeek.
  ///
  /// In en, this message translates to:
  /// **'CO₂ this week'**
  String get classCo2ThisWeek;

  /// No description provided for @classParticipationCumulative.
  ///
  /// In en, this message translates to:
  /// **'{pct} of class has checked in (cumulative)'**
  String classParticipationCumulative(String pct);

  /// No description provided for @classScopeClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get classScopeClass;

  /// No description provided for @classScopeSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get classScopeSchool;

  /// No description provided for @leaderboardLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load leaderboard'**
  String get leaderboardLoadError;

  /// No description provided for @leaderboardNoStudents.
  ///
  /// In en, this message translates to:
  /// **'No students yet'**
  String get leaderboardNoStudents;

  /// No description provided for @classTransportTitle.
  ///
  /// In en, this message translates to:
  /// **'Class Transport Modes'**
  String get classTransportTitle;

  /// No description provided for @classTransportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How your class gets to school — all check-ins'**
  String get classTransportSubtitle;

  /// No description provided for @classNoCheckinsYet.
  ///
  /// In en, this message translates to:
  /// **'No check-ins yet. Be the first to check in!'**
  String get classNoCheckinsYet;

  /// No description provided for @transportWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get transportWalk;

  /// No description provided for @transportCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get transportCycle;

  /// No description provided for @transportMicrobus.
  ///
  /// In en, this message translates to:
  /// **'Microbus'**
  String get transportMicrobus;

  /// No description provided for @transportBus.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get transportBus;

  /// No description provided for @transportCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get transportCar;

  /// No description provided for @transportMotorbike.
  ///
  /// In en, this message translates to:
  /// **'Motorbike'**
  String get transportMotorbike;

  /// No description provided for @transportOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get transportOther;

  /// No description provided for @classMsgSmallChoices.
  ///
  /// In en, this message translates to:
  /// **'Every small choice adds up. Keep going!'**
  String get classMsgSmallChoices;

  /// No description provided for @classMsgNepalisFuture.
  ///
  /// In en, this message translates to:
  /// **'Nepal\'s future is greener because of you'**
  String get classMsgNepalisFuture;

  /// No description provided for @classMsgDifference.
  ///
  /// In en, this message translates to:
  /// **'You\'re making a difference, one day at a time'**
  String get classMsgDifference;

  /// No description provided for @classMsgInspire.
  ///
  /// In en, this message translates to:
  /// **'Your choices inspire your classmates'**
  String get classMsgInspire;

  /// No description provided for @classMsgThanks.
  ///
  /// In en, this message translates to:
  /// **'The planet thanks you for today'**
  String get classMsgThanks;

  /// No description provided for @classFullParticipation.
  ///
  /// In en, this message translates to:
  /// **'Full class participation! Incredible!'**
  String get classFullParticipation;

  /// No description provided for @classExcellentJob.
  ///
  /// In en, this message translates to:
  /// **'Excellent job, class! Almost there!'**
  String get classExcellentJob;

  /// No description provided for @classGreatEffort.
  ///
  /// In en, this message translates to:
  /// **'Great effort — keep the momentum!'**
  String get classGreatEffort;

  /// No description provided for @classEveryCheckin.
  ///
  /// In en, this message translates to:
  /// **'Every check-in helps the planet!'**
  String get classEveryCheckin;

  /// No description provided for @classParticipationZero.
  ///
  /// In en, this message translates to:
  /// **'0% class has checked in'**
  String get classParticipationZero;

  /// No description provided for @classParticipationPct.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of class has checked in'**
  String classParticipationPct(int pct);

  /// No description provided for @classChallengesTitle.
  ///
  /// In en, this message translates to:
  /// **'Class Challenges'**
  String get classChallengesTitle;

  /// No description provided for @classNoChallenges.
  ///
  /// In en, this message translates to:
  /// **'No challenges added by teacher yet'**
  String get classNoChallenges;

  /// No description provided for @classNoChallengesSub.
  ///
  /// In en, this message translates to:
  /// **'Check back later — your teacher will add eco-challenges here.'**
  String get classNoChallengesSub;

  /// No description provided for @classSubmittedCount.
  ///
  /// In en, this message translates to:
  /// **'{submitted} of {total} submitted'**
  String classSubmittedCount(int submitted, int total);

  /// No description provided for @classSubmittedAwaitingReview.
  ///
  /// In en, this message translates to:
  /// **'Submitted — awaiting review'**
  String get classSubmittedAwaitingReview;

  /// No description provided for @classSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get classSubmitting;

  /// No description provided for @classSubmitWithPhoto.
  ///
  /// In en, this message translates to:
  /// **'Submit with Photo'**
  String get classSubmitWithPhoto;

  /// No description provided for @classSubmittedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Submitted! Awaiting teacher approval.'**
  String get classSubmittedSuccess;

  /// No description provided for @classYouLabel.
  ///
  /// In en, this message translates to:
  /// **'(You)'**
  String get classYouLabel;

  /// No description provided for @classMetricCo2Saved.
  ///
  /// In en, this message translates to:
  /// **'CO₂ saved\nthis week'**
  String get classMetricCo2Saved;

  /// No description provided for @classMetricGreenTrips.
  ///
  /// In en, this message translates to:
  /// **'Green trips\nthis week'**
  String get classMetricGreenTrips;

  /// No description provided for @classMetricQuizzesPassed.
  ///
  /// In en, this message translates to:
  /// **'Quizzes\npassed'**
  String get classMetricQuizzesPassed;

  /// No description provided for @classMetricTreesEquiv.
  ///
  /// In en, this message translates to:
  /// **'Trees\nequivalent'**
  String get classMetricTreesEquiv;

  /// No description provided for @classWeeklyGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal: {saved} / {goal} kg saved'**
  String classWeeklyGoalLabel(String saved, String goal);

  /// No description provided for @learnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Earn XP by watching, quizzing & completing challenges'**
  String get learnSubtitle;

  /// No description provided for @learnChallengesTab.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get learnChallengesTab;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @videosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No videos yet — check back soon'**
  String get videosEmpty;

  /// No description provided for @videosEmptyCat.
  ///
  /// In en, this message translates to:
  /// **'No {cat} videos yet'**
  String videosEmptyCat(String cat);

  /// No description provided for @learnBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn & Earn XP'**
  String get learnBannerTitle;

  /// No description provided for @learnBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Watch climate videos from your teacher. Each completed video earns XP and helps you level up as an eco-warrior!'**
  String get learnBannerBody;

  /// No description provided for @videoWatchedBadge.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get videoWatchedBadge;

  /// No description provided for @videoRewatch.
  ///
  /// In en, this message translates to:
  /// **'Rewatch'**
  String get videoRewatch;

  /// No description provided for @quizzesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No quizzes yet — your teacher will add them soon'**
  String get quizzesEmpty;

  /// No description provided for @quizCountAndXp.
  ///
  /// In en, this message translates to:
  /// **'{count} questions • +{xp} XP'**
  String quizCountAndXp(int count, int xp);

  /// No description provided for @learnQuizStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get learnQuizStart;

  /// No description provided for @challengesRedirectTitle.
  ///
  /// In en, this message translates to:
  /// **'Challenges are in your Classroom'**
  String get challengesRedirectTitle;

  /// No description provided for @challengesRedirectBody.
  ///
  /// In en, this message translates to:
  /// **'Head to the Classroom tab to see active challenges, submit your proof, and compete for top 3.'**
  String get challengesRedirectBody;

  /// No description provided for @goToClassroomButton.
  ///
  /// In en, this message translates to:
  /// **'Go to Classroom'**
  String get goToClassroomButton;

  /// No description provided for @climateIdentityJourneyAhead.
  ///
  /// In en, this message translates to:
  /// **'Your journey ahead:'**
  String get climateIdentityJourneyAhead;

  /// No description provided for @climateIdentityYouAreHere.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get climateIdentityYouAreHere;

  /// No description provided for @levelNameNewWarrior.
  ///
  /// In en, this message translates to:
  /// **'New Warrior'**
  String get levelNameNewWarrior;

  /// No description provided for @levelNameEcoExplorer.
  ///
  /// In en, this message translates to:
  /// **'Eco Explorer'**
  String get levelNameEcoExplorer;

  /// No description provided for @levelNameGreenGuardian.
  ///
  /// In en, this message translates to:
  /// **'Green Guardian'**
  String get levelNameGreenGuardian;

  /// No description provided for @levelNameClimateChampion.
  ///
  /// In en, this message translates to:
  /// **'Climate Champion'**
  String get levelNameClimateChampion;

  /// No description provided for @levelNameLegend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get levelNameLegend;

  /// No description provided for @levelShortWarrior.
  ///
  /// In en, this message translates to:
  /// **'Warrior'**
  String get levelShortWarrior;

  /// No description provided for @levelShortExplorer.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get levelShortExplorer;

  /// No description provided for @levelShortGuardian.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get levelShortGuardian;

  /// No description provided for @levelShortChampion.
  ///
  /// In en, this message translates to:
  /// **'Champion'**
  String get levelShortChampion;

  /// No description provided for @studentsTotal.
  ///
  /// In en, this message translates to:
  /// **'{total} total'**
  String studentsTotal(int total);

  /// No description provided for @studentsCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'{n} checked in'**
  String studentsCheckedIn(int n);

  /// No description provided for @challengeTypeGlobal.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get challengeTypeGlobal;

  /// No description provided for @challengeTypeIndividual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get challengeTypeIndividual;

  /// No description provided for @challengeTypeWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get challengeTypeWeekly;

  /// No description provided for @studentsSubmittedCount.
  ///
  /// In en, this message translates to:
  /// **'{n} student(s) submitted'**
  String studentsSubmittedCount(int n);

  /// No description provided for @timeAgoJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeAgoJustNow;

  /// No description provided for @timeAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n}m ago'**
  String timeAgoMinutes(int n);

  /// No description provided for @timeAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{n}h ago'**
  String timeAgoHours(int n);

  /// No description provided for @timeAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{n}d ago'**
  String timeAgoDays(int n);

  /// No description provided for @timeAgoWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n}w ago'**
  String timeAgoWeeks(int n);

  /// No description provided for @taskApproveXpAward.
  ///
  /// In en, this message translates to:
  /// **'Approving awards +{xp} XP to the student'**
  String taskApproveXpAward(int xp);

  /// No description provided for @publishingQuizLabel.
  ///
  /// In en, this message translates to:
  /// **'Publishing quiz…'**
  String get publishingQuizLabel;

  /// No description provided for @optionALabel.
  ///
  /// In en, this message translates to:
  /// **'Option A'**
  String get optionALabel;

  /// No description provided for @optionBLabel.
  ///
  /// In en, this message translates to:
  /// **'Option B'**
  String get optionBLabel;

  /// No description provided for @optionCLabel.
  ///
  /// In en, this message translates to:
  /// **'Option C'**
  String get optionCLabel;

  /// No description provided for @optionDLabel.
  ///
  /// In en, this message translates to:
  /// **'Option D'**
  String get optionDLabel;

  /// No description provided for @publishQuizButton.
  ///
  /// In en, this message translates to:
  /// **'Publish Quiz'**
  String get publishQuizButton;

  /// No description provided for @reportPeriodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get reportPeriodToday;

  /// No description provided for @reportPeriodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get reportPeriodThisWeek;

  /// No description provided for @reportPeriodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get reportPeriodThisMonth;

  /// No description provided for @reportPeriodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get reportPeriodLastMonth;

  /// No description provided for @reportPeriodCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom Range'**
  String get reportPeriodCustomRange;

  /// No description provided for @saveChangesButton.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChangesButton;

  /// No description provided for @categoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get categoryTransport;

  /// No description provided for @categoryEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get categoryEnergy;

  /// No description provided for @categoryWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get categoryWater;

  /// No description provided for @categoryWaste.
  ///
  /// In en, this message translates to:
  /// **'Waste'**
  String get categoryWaste;

  /// No description provided for @categoryCarbon.
  ///
  /// In en, this message translates to:
  /// **'Carbon'**
  String get categoryCarbon;

  /// No description provided for @checkInSectionTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel & Transport'**
  String get checkInSectionTravel;

  /// No description provided for @checkInSectionTravelSub.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start with how you traveled today.'**
  String get checkInSectionTravelSub;

  /// No description provided for @checkInSectionFoodSub.
  ///
  /// In en, this message translates to:
  /// **'Let\'s look at your meals and water choices.'**
  String get checkInSectionFoodSub;

  /// No description provided for @checkInSectionWaste.
  ///
  /// In en, this message translates to:
  /// **'Waste & Resources'**
  String get checkInSectionWaste;

  /// No description provided for @checkInSectionWasteSub.
  ///
  /// In en, this message translates to:
  /// **'Let\'s think about how we use and dispose.'**
  String get checkInSectionWasteSub;

  /// No description provided for @checkInSectionEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy Usage'**
  String get checkInSectionEnergy;

  /// No description provided for @checkInSectionEnergySub.
  ///
  /// In en, this message translates to:
  /// **'How many periods was each item left on in an empty room?'**
  String get checkInSectionEnergySub;

  /// No description provided for @learnVideoLoadError.
  ///
  /// In en, this message translates to:
  /// **'Error loading videos'**
  String get learnVideoLoadError;

  /// No description provided for @learnQuizLoadError.
  ///
  /// In en, this message translates to:
  /// **'Error loading quizzes'**
  String get learnQuizLoadError;

  /// No description provided for @learnNoQuizzesYet.
  ///
  /// In en, this message translates to:
  /// **'No quizzes yet — your teacher will add them soon'**
  String get learnNoQuizzesYet;

  /// No description provided for @classSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String classSubmitError(String error);

  /// No description provided for @categoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// No description provided for @couldNotReadFile.
  ///
  /// In en, this message translates to:
  /// **'Could not read file contents. Please try again.'**
  String get couldNotReadFile;

  /// No description provided for @csvValidLabel.
  ///
  /// In en, this message translates to:
  /// **'valid'**
  String get csvValidLabel;

  /// No description provided for @csvInvalidLabel.
  ///
  /// In en, this message translates to:
  /// **'invalid'**
  String get csvInvalidLabel;

  /// No description provided for @selectCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Select category (optional)'**
  String get selectCategoryHint;

  /// No description provided for @deleteVideoDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"? This also removes linked quizzes.'**
  String deleteVideoDialogBody(String title);

  /// No description provided for @summaryCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Summary copied to clipboard'**
  String get summaryCopiedToClipboard;

  /// No description provided for @reportExportButton.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get reportExportButton;

  /// No description provided for @reportPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period: {period}'**
  String reportPeriodLabel(String period);

  /// No description provided for @reportGeneratedLabel.
  ///
  /// In en, this message translates to:
  /// **'Generated: {date}'**
  String reportGeneratedLabel(String date);

  /// No description provided for @reportSectionSchoolSnapshot.
  ///
  /// In en, this message translates to:
  /// **'School Snapshot'**
  String get reportSectionSchoolSnapshot;

  /// No description provided for @reportSectionCarbonFootprint.
  ///
  /// In en, this message translates to:
  /// **'Carbon Footprint Summary'**
  String get reportSectionCarbonFootprint;

  /// No description provided for @reportSectionTrendChart.
  ///
  /// In en, this message translates to:
  /// **'Trend Chart'**
  String get reportSectionTrendChart;

  /// No description provided for @reportSectionClassComparison.
  ///
  /// In en, this message translates to:
  /// **'Class Comparison'**
  String get reportSectionClassComparison;

  /// No description provided for @reportSectionClassRanking.
  ///
  /// In en, this message translates to:
  /// **'Class Sustainability Ranking'**
  String get reportSectionClassRanking;

  /// No description provided for @reportSectionActivityCategory.
  ///
  /// In en, this message translates to:
  /// **'Activity Category Breakdown'**
  String get reportSectionActivityCategory;

  /// No description provided for @reportSectionStudentParticipation.
  ///
  /// In en, this message translates to:
  /// **'Student Participation'**
  String get reportSectionStudentParticipation;

  /// No description provided for @reportSectionTeacherVerification.
  ///
  /// In en, this message translates to:
  /// **'Teacher Verification'**
  String get reportSectionTeacherVerification;

  /// No description provided for @reportSectionEnvironmentalImpact.
  ///
  /// In en, this message translates to:
  /// **'Environmental Impact Summary'**
  String get reportSectionEnvironmentalImpact;

  /// No description provided for @reportSectionRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations & Actions Log'**
  String get reportSectionRecommendations;

  /// No description provided for @reportLowDataWarning.
  ///
  /// In en, this message translates to:
  /// **'Low data — submission rate below 60%'**
  String get reportLowDataWarning;

  /// No description provided for @reportCategoryTransportLowEmission.
  ///
  /// In en, this message translates to:
  /// **'Transport (low-emission)'**
  String get reportCategoryTransportLowEmission;

  /// No description provided for @reportCategoryFoodSustainability.
  ///
  /// In en, this message translates to:
  /// **'Food Sustainability'**
  String get reportCategoryFoodSustainability;

  /// No description provided for @reportCategoryWasteManagement.
  ///
  /// In en, this message translates to:
  /// **'Waste Management'**
  String get reportCategoryWasteManagement;

  /// No description provided for @reportCategoryEnergyAwareness.
  ///
  /// In en, this message translates to:
  /// **'Energy Awareness'**
  String get reportCategoryEnergyAwareness;

  /// No description provided for @reportCategoryReusable.
  ///
  /// In en, this message translates to:
  /// **'Reusable Products'**
  String get reportCategoryReusable;

  /// No description provided for @metricTotalSubmissions.
  ///
  /// In en, this message translates to:
  /// **'Total Submissions'**
  String get metricTotalSubmissions;

  /// No description provided for @metricVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get metricVerified;

  /// No description provided for @metricAvgVerificationTime.
  ///
  /// In en, this message translates to:
  /// **'Avg Verification Time'**
  String get metricAvgVerificationTime;

  /// No description provided for @csvRowsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} rows total'**
  String csvRowsTotal(int count);

  /// No description provided for @tableHeaderClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get tableHeaderClass;

  /// No description provided for @tableHeaderAvgCo2.
  ///
  /// In en, this message translates to:
  /// **'Avg CO₂'**
  String get tableHeaderAvgCo2;

  /// No description provided for @tableHeaderRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get tableHeaderRate;

  /// No description provided for @tableHeaderTopSource.
  ///
  /// In en, this message translates to:
  /// **'Top Source'**
  String get tableHeaderTopSource;

  /// No description provided for @tableHeaderEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Enrolled'**
  String get tableHeaderEnrolled;

  /// No description provided for @tableHeaderSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get tableHeaderSubmitted;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
