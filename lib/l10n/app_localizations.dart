import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Elpis'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your calm guide to life in the US'**
  String get tagline;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'How can I help today?'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Write in your language. I can help with the RMV, other state DMVs, MyChart, MassHealth, and English phone calls.'**
  String get emptyBody;

  /// No description provided for @composerHint.
  ///
  /// In en, this message translates to:
  /// **'Write here'**
  String get composerHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get history;

  /// No description provided for @newChat.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get newChat;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your conversations appear here.'**
  String get historyEmpty;

  /// No description provided for @nextSteps.
  ///
  /// In en, this message translates to:
  /// **'Next steps'**
  String get nextSteps;

  /// No description provided for @englishScript.
  ///
  /// In en, this message translates to:
  /// **'On the call, say'**
  String get englishScript;

  /// No description provided for @copyScript.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyScript;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Script copied'**
  String get copied;

  /// No description provided for @voiceSoon.
  ///
  /// In en, this message translates to:
  /// **'Voice is coming soon. For now, type in your language.'**
  String get voiceSoon;

  /// No description provided for @voice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voice;

  /// No description provided for @localMode.
  ///
  /// In en, this message translates to:
  /// **'Local assistant'**
  String get localMode;

  /// No description provided for @connectedMode.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectedMode;

  /// No description provided for @errorRetry.
  ///
  /// In en, this message translates to:
  /// **'I could not reply just now. Try again.'**
  String get errorRetry;

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'Elpis is thinking'**
  String get thinking;

  /// No description provided for @tryExample.
  ///
  /// In en, this message translates to:
  /// **'Try an example'**
  String get tryExample;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the conversation. Try again.'**
  String get saveFailed;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sync conversations. Try again.'**
  String get syncFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get navServices;

  /// No description provided for @navAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get navAccounts;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navProfile;

  /// No description provided for @accountsAndConnections.
  ///
  /// In en, this message translates to:
  /// **'Accounts and connections'**
  String get accountsAndConnections;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @skills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get skills;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @serverFallback.
  ///
  /// In en, this message translates to:
  /// **'The server did not respond. Elpis used the local assistant.'**
  String get serverFallback;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @onboardingIntro.
  ///
  /// In en, this message translates to:
  /// **'Language, country, and state help Elpis understand you.'**
  String get onboardingIntro;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get yourAccount;

  /// No description provided for @yourProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get yourProfile;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @enterElpis.
  ///
  /// In en, this message translates to:
  /// **'Enter Elpis'**
  String get enterElpis;

  /// No description provided for @whatName.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get whatName;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @profileStaysPrivate.
  ///
  /// In en, this message translates to:
  /// **'This profile stays in your Elpis account. Elpis does not ask for passwords from other sites.'**
  String get profileStaysPrivate;

  /// No description provided for @whichCountry.
  ///
  /// In en, this message translates to:
  /// **'Which country are you from?'**
  String get whichCountry;

  /// No description provided for @countryHelps.
  ///
  /// In en, this message translates to:
  /// **'Your country helps Elpis understand the way you speak.'**
  String get countryHelps;

  /// No description provided for @whichState.
  ///
  /// In en, this message translates to:
  /// **'Which US state do you live in?'**
  String get whichState;

  /// No description provided for @stateHelps.
  ///
  /// In en, this message translates to:
  /// **'The DMV, insurance, and offices change from state to state.'**
  String get stateHelps;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsLanguageHelp.
  ///
  /// In en, this message translates to:
  /// **'This language is used everywhere in Elpis. You can change it here.'**
  String get settingsLanguageHelp;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// No description provided for @profileSavedHelp.
  ///
  /// In en, this message translates to:
  /// **'Elpis keeps this profile in your account. It never asks for passwords from other sites.'**
  String get profileSavedHelp;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @helloName.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloName(String name);

  /// No description provided for @hubIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a skill or a service, or open an official account.'**
  String get hubIntro;

  /// No description provided for @talkToElpis.
  ///
  /// In en, this message translates to:
  /// **'Talk to Elpis'**
  String get talkToElpis;

  /// No description provided for @officialAccounts.
  ///
  /// In en, this message translates to:
  /// **'Official accounts'**
  String get officialAccounts;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get pleaseWait;

  /// No description provided for @sendLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get sendLink;

  /// No description provided for @savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get savePassword;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot my password'**
  String get forgotPassword;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email.'**
  String get invalidEmail;

  /// No description provided for @passwordMin.
  ///
  /// In en, this message translates to:
  /// **'The password needs at least 8 characters.'**
  String get passwordMin;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordMismatch;

  /// No description provided for @confirmEmailThenSignIn.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm the account, then sign in.'**
  String get confirmEmailThenSignIn;

  /// No description provided for @resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'If that account exists, we sent a link to create a new password.'**
  String get resetEmailSent;

  /// No description provided for @createNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Create a new password.'**
  String get createNewPassword;

  /// No description provided for @resetIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send a link to create a new password.'**
  String get resetIntro;

  /// No description provided for @signInIntro.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your account. Your conversations and profile stay with you.'**
  String get signInIntro;

  /// No description provided for @createIntro.
  ///
  /// In en, this message translates to:
  /// **'Create your account. Your conversations and profile stay with you.'**
  String get createIntro;

  /// No description provided for @authPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Elpis stores the password for this account. It never asks for the RMV, MyChart, MassHealth, or email password.'**
  String get authPrivacy;

  /// No description provided for @wrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get wrongCredentials;

  /// No description provided for @rateLimited.
  ///
  /// In en, this message translates to:
  /// **'There were too many attempts. Wait a moment and try again.'**
  String get rateLimited;

  /// No description provided for @confirmEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Confirm the email before signing in.'**
  String get confirmEmailFirst;

  /// No description provided for @emailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'That email already has an account. Sign in with it.'**
  String get emailAlreadyRegistered;

  /// No description provided for @couldNotComplete.
  ///
  /// In en, this message translates to:
  /// **'Could not finish. Try again.'**
  String get couldNotComplete;

  /// No description provided for @accountsSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sync accounts. Try again.'**
  String get accountsSyncFailed;

  /// No description provided for @linkedSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the connected account. Try again.'**
  String get linkedSaveFailed;

  /// No description provided for @connectionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Some accounts can be connected with official permission. The RMV and DMV cannot. For those, you sign in on the official site and Elpis continues the task when you return.'**
  String get connectionsIntro;

  /// No description provided for @canConnect.
  ///
  /// In en, this message translates to:
  /// **'Can be connected'**
  String get canConnect;

  /// No description provided for @officialSites.
  ///
  /// In en, this message translates to:
  /// **'Official sites'**
  String get officialSites;

  /// No description provided for @sampleConnected.
  ///
  /// In en, this message translates to:
  /// **'Sample connected. Real data arrives when official authorization exists.'**
  String get sampleConnected;

  /// No description provided for @removeSample.
  ///
  /// In en, this message translates to:
  /// **'Remove sample'**
  String get removeSample;

  /// No description provided for @connectSample.
  ///
  /// In en, this message translates to:
  /// **'Connect sample'**
  String get connectSample;

  /// No description provided for @noRealConnectionYet.
  ///
  /// In en, this message translates to:
  /// **'There is no real connection in this prototype yet.'**
  String get noRealConnectionYet;

  /// No description provided for @sampleCalendar.
  ///
  /// In en, this message translates to:
  /// **'Sample: RMV appointment on Tuesday at 10:00.'**
  String get sampleCalendar;

  /// No description provided for @sampleMail.
  ///
  /// In en, this message translates to:
  /// **'Sample: the RMV sent the link to choose a date and time. That link expires in 24 hours.'**
  String get sampleMail;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @uscisOpened.
  ///
  /// In en, this message translates to:
  /// **'You opened official Case Status. Come back and say what happened.'**
  String get uscisOpened;

  /// No description provided for @uscisChecked.
  ///
  /// In en, this message translates to:
  /// **'You checked the status on the official site.'**
  String get uscisChecked;

  /// No description provided for @uscisBlocked.
  ///
  /// In en, this message translates to:
  /// **'You could not check. Elpis can prepare the call.'**
  String get uscisBlocked;

  /// No description provided for @uscisIdle.
  ///
  /// In en, this message translates to:
  /// **'Not started yet. Case Status is public and does not ask for an account.'**
  String get uscisIdle;

  /// No description provided for @loginOpened.
  ///
  /// In en, this message translates to:
  /// **'You opened the official login. Come back and say what happened.'**
  String get loginOpened;

  /// No description provided for @loginSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You signed in on the official site. Submission stays there.'**
  String get loginSignedIn;

  /// No description provided for @loginBlocked.
  ///
  /// In en, this message translates to:
  /// **'You could not sign in. Elpis can prepare the call.'**
  String get loginBlocked;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'There is no account yet. Create it on the official site.'**
  String get loginNoAccount;

  /// No description provided for @loginIdle.
  ///
  /// In en, this message translates to:
  /// **'Not started yet. Login stays on the official site.'**
  String get loginIdle;

  /// No description provided for @gmailBody.
  ///
  /// In en, this message translates to:
  /// **'Connect Gmail so Elpis can read recent mail and explain a message in your language. You sign in with Google. Elpis never asks for your Gmail password and cannot send or delete mail.'**
  String get gmailBody;

  /// No description provided for @outlookBody.
  ///
  /// In en, this message translates to:
  /// **'The real connection uses Microsoft authorization. Without that key, Elpis shows a sample of office and clinic emails.'**
  String get outlookBody;

  /// No description provided for @yahooBody.
  ///
  /// In en, this message translates to:
  /// **'The real connection uses Yahoo authorization. Without that key, Elpis shows a sample of office and clinic notices.'**
  String get yahooBody;

  /// No description provided for @calendarBody.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Calendar so Elpis can see RMV, clinic, and immigration times for the next 14 days. You sign in with Google. Elpis never asks for your Google password.'**
  String get calendarBody;

  /// No description provided for @mychartRecordsBody.
  ///
  /// In en, this message translates to:
  /// **'The real records connection uses the hospital\'s official login and Epic registration. Until then, open the portal and come back so Elpis can continue.'**
  String get mychartRecordsBody;

  /// No description provided for @masshealthRecordsBody.
  ///
  /// In en, this message translates to:
  /// **'The official API can share coverage data after MassHealth approves the app. Applications and renewals stay on MA Login.'**
  String get masshealthRecordsBody;

  /// No description provided for @icloudBody.
  ///
  /// In en, this message translates to:
  /// **'Apple does not offer email connection for other apps. Use Gmail or Outlook, or paste the notice here in the chat.'**
  String get icloudBody;

  /// No description provided for @couldNotOpenSite.
  ///
  /// In en, this message translates to:
  /// **'Could not open the site. Copy this link: {url}'**
  String couldNotOpenSite(String url);

  /// No description provided for @uscisPublicIntro.
  ///
  /// In en, this message translates to:
  /// **'Case Status is public. Elpis does not enter your USCIS account. When you come back, we continue the task here.'**
  String get uscisPublicIntro;

  /// No description provided for @officialLoginIntro.
  ///
  /// In en, this message translates to:
  /// **'Sign-in happens on the official site. Elpis does not receive the password. When you come back, we continue the task here.'**
  String get officialLoginIntro;

  /// No description provided for @openOfficialCaseStatus.
  ///
  /// In en, this message translates to:
  /// **'Open official Case Status.'**
  String get openOfficialCaseStatus;

  /// No description provided for @openOfficialLogin.
  ///
  /// In en, this message translates to:
  /// **'Open the official login.'**
  String get openOfficialLogin;

  /// No description provided for @pasteReceiptYourself.
  ///
  /// In en, this message translates to:
  /// **'Paste the receipt number yourself.'**
  String get pasteReceiptYourself;

  /// No description provided for @signInYourself.
  ///
  /// In en, this message translates to:
  /// **'Sign in yourself.'**
  String get signInYourself;

  /// No description provided for @comeBackAndTell.
  ///
  /// In en, this message translates to:
  /// **'Come back to Elpis and tell me what happened.'**
  String get comeBackAndTell;

  /// No description provided for @openOfficialCaseStatusButton.
  ///
  /// In en, this message translates to:
  /// **'Open official Case Status'**
  String get openOfficialCaseStatusButton;

  /// No description provided for @openOfficialLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Open official login'**
  String get openOfficialLoginButton;

  /// No description provided for @whenYouReturnChoose.
  ///
  /// In en, this message translates to:
  /// **'When you come back from the official site, choose what happened.'**
  String get whenYouReturnChoose;

  /// No description provided for @alreadyCheckedStatus.
  ///
  /// In en, this message translates to:
  /// **'I already checked the status'**
  String get alreadyCheckedStatus;

  /// No description provided for @managedToSignIn.
  ///
  /// In en, this message translates to:
  /// **'I signed in'**
  String get managedToSignIn;

  /// No description provided for @couldNotCheck.
  ///
  /// In en, this message translates to:
  /// **'I could not check'**
  String get couldNotCheck;

  /// No description provided for @couldNotSignIn.
  ///
  /// In en, this message translates to:
  /// **'I could not sign in'**
  String get couldNotSignIn;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'I do not have an account yet'**
  String get noAccountYet;

  /// No description provided for @openOfficialAccountPage.
  ///
  /// In en, this message translates to:
  /// **'Open the official account page'**
  String get openOfficialAccountPage;

  /// No description provided for @signedInRecorded.
  ///
  /// In en, this message translates to:
  /// **'It is recorded that you signed in on the official site. Submission stays there.'**
  String get signedInRecorded;

  /// No description provided for @createMychartAccount.
  ///
  /// In en, this message translates to:
  /// **'Create the account on your hospital site or use the activation code. Then come back and tap I signed in.'**
  String get createMychartAccount;

  /// No description provided for @createMasshealthAccount.
  ///
  /// In en, this message translates to:
  /// **'If you are under 65, create an MA Login account at mahix.org. Then come back and tap I signed in.'**
  String get createMasshealthAccount;

  /// No description provided for @createRmvAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a personal MyMassGov account and return to myRMV. Then tap I signed in.'**
  String get createRmvAccount;

  /// No description provided for @uscisNoAccountNeeded.
  ///
  /// In en, this message translates to:
  /// **'Case Status does not ask for an account. Open the official site, paste the receipt number, and come back.'**
  String get uscisNoAccountNeeded;

  /// No description provided for @createSsaAccount.
  ///
  /// In en, this message translates to:
  /// **'Create or sign in to my Social Security with Login.gov or ID.me. Then come back and tap I signed in.'**
  String get createSsaAccount;

  /// No description provided for @createDmvAccount.
  ///
  /// In en, this message translates to:
  /// **'Create the account on the official DMV site. Then come back and tap I signed in.'**
  String get createDmvAccount;

  /// No description provided for @prepareMasshealth.
  ///
  /// In en, this message translates to:
  /// **'Prepare MassHealth'**
  String get prepareMasshealth;

  /// No description provided for @masshealthPrepIntro.
  ///
  /// In en, this message translates to:
  /// **'You already signed in on the official site. Note what you will do. Submission stays on MA Login.'**
  String get masshealthPrepIntro;

  /// No description provided for @prepareMychart.
  ///
  /// In en, this message translates to:
  /// **'Prepare MyChart'**
  String get prepareMychart;

  /// No description provided for @mychartPrepIntroSession.
  ///
  /// In en, this message translates to:
  /// **'You already found the portal. Note the hospital and what you need. Submission stays on MyChart.'**
  String get mychartPrepIntroSession;

  /// No description provided for @prepareUscis.
  ///
  /// In en, this message translates to:
  /// **'Prepare the USCIS case'**
  String get prepareUscis;

  /// No description provided for @uscisPrepIntro.
  ///
  /// In en, this message translates to:
  /// **'Note the type of notice. The receipt number is pasted only on the official site.'**
  String get uscisPrepIntro;

  /// No description provided for @prepareSsa.
  ///
  /// In en, this message translates to:
  /// **'Prepare Social Security'**
  String get prepareSsa;

  /// No description provided for @ssaPrepIntro.
  ///
  /// In en, this message translates to:
  /// **'You already signed in to my Social Security. Note what you will do. Submission stays on the official site.'**
  String get ssaPrepIntro;

  /// No description provided for @prepareDmv.
  ///
  /// In en, this message translates to:
  /// **'Prepare the DMV'**
  String get prepareDmv;

  /// No description provided for @dmvPrepIntroSession.
  ///
  /// In en, this message translates to:
  /// **'You already signed in on the official DMV site. Note what you will do. Submission stays on that site.'**
  String get dmvPrepIntroSession;

  /// No description provided for @packetName.
  ///
  /// In en, this message translates to:
  /// **'Name: {name}'**
  String packetName(String name);

  /// No description provided for @packetCity.
  ///
  /// In en, this message translates to:
  /// **'City: {city}'**
  String packetCity(String city);

  /// No description provided for @packetRequest.
  ///
  /// In en, this message translates to:
  /// **'Request: {detail}'**
  String packetRequest(String detail);

  /// No description provided for @packetExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires: {date}'**
  String packetExpires(String date);

  /// No description provided for @returnMaLogin.
  ///
  /// In en, this message translates to:
  /// **'Go back to MA Login and finish the request yourself.'**
  String get returnMaLogin;

  /// No description provided for @doNotWriteSsnOrPassword.
  ///
  /// In en, this message translates to:
  /// **'Do not write the SSN or password in Elpis.'**
  String get doNotWriteSsnOrPassword;

  /// No description provided for @returnMychart.
  ///
  /// In en, this message translates to:
  /// **'Go back to MyChart and finish the request yourself.'**
  String get returnMychart;

  /// No description provided for @openCaseStatusPasteReceipt.
  ///
  /// In en, this message translates to:
  /// **'Open Case Status and paste the receipt number.'**
  String get openCaseStatusPasteReceipt;

  /// No description provided for @unclearNoticeBringToElpis.
  ///
  /// In en, this message translates to:
  /// **'If the notice is not clear, bring the text to Elpis.'**
  String get unclearNoticeBringToElpis;

  /// No description provided for @returnSsa.
  ///
  /// In en, this message translates to:
  /// **'Go back to my Social Security and finish the request yourself.'**
  String get returnSsa;

  /// No description provided for @doNotWriteSsn.
  ///
  /// In en, this message translates to:
  /// **'Do not write the SSN in Elpis.'**
  String get doNotWriteSsn;

  /// No description provided for @returnDmv.
  ///
  /// In en, this message translates to:
  /// **'Go back to the DMV site and finish the request yourself.'**
  String get returnDmv;

  /// No description provided for @askHelpSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Ask for help signing in'**
  String get askHelpSigningIn;

  /// No description provided for @callFromYourPhone.
  ///
  /// In en, this message translates to:
  /// **'The call comes from your phone. Elpis does not speak for you.'**
  String get callFromYourPhone;

  /// No description provided for @skillCallTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare a call'**
  String get skillCallTitle;

  /// No description provided for @skillCallBody.
  ///
  /// In en, this message translates to:
  /// **'Build what to say in English, in your own way of speaking.'**
  String get skillCallBody;

  /// No description provided for @skillCallPrompt.
  ///
  /// In en, this message translates to:
  /// **'Prepare the English call.'**
  String get skillCallPrompt;

  /// No description provided for @skillInterpreterTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for an interpreter'**
  String get skillInterpreterTitle;

  /// No description provided for @skillInterpreterBody.
  ///
  /// In en, this message translates to:
  /// **'Shows how to ask for help in your language during the appointment.'**
  String get skillInterpreterBody;

  /// No description provided for @skillInterpreterPrompt.
  ///
  /// In en, this message translates to:
  /// **'How do I ask for an interpreter?'**
  String get skillInterpreterPrompt;

  /// No description provided for @skillPlateTitle.
  ///
  /// In en, this message translates to:
  /// **'Renew the plate'**
  String get skillPlateTitle;

  /// No description provided for @skillPlateBody.
  ///
  /// In en, this message translates to:
  /// **'Prepares the short myRMV renewal. You sign in and pay.'**
  String get skillPlateBody;

  /// No description provided for @skillPlatePrompt.
  ///
  /// In en, this message translates to:
  /// **'I want to renew my car plate.'**
  String get skillPlatePrompt;

  /// No description provided for @skillAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Book an RMV appointment'**
  String get skillAppointmentTitle;

  /// No description provided for @skillAppointmentBody.
  ///
  /// In en, this message translates to:
  /// **'Prepares the request. The appointment and email link stay on myRMV.'**
  String get skillAppointmentBody;

  /// No description provided for @skillAppointmentPrompt.
  ///
  /// In en, this message translates to:
  /// **'I need to book an RMV appointment.'**
  String get skillAppointmentPrompt;

  /// No description provided for @skillUscisTitle.
  ///
  /// In en, this message translates to:
  /// **'USCIS case status'**
  String get skillUscisTitle;

  /// No description provided for @skillUscisBody.
  ///
  /// In en, this message translates to:
  /// **'Opens official Case Status and explains the notice.'**
  String get skillUscisBody;

  /// No description provided for @skillUscisPrompt.
  ///
  /// In en, this message translates to:
  /// **'I want to see my USCIS case status.'**
  String get skillUscisPrompt;

  /// No description provided for @skillFormsTitle.
  ///
  /// In en, this message translates to:
  /// **'Understand a form'**
  String get skillFormsTitle;

  /// No description provided for @skillFormsBody.
  ///
  /// In en, this message translates to:
  /// **'Explains the fields without asking for full document numbers.'**
  String get skillFormsBody;

  /// No description provided for @skillFormsPrompt.
  ///
  /// In en, this message translates to:
  /// **'I need help with a form.'**
  String get skillFormsPrompt;

  /// No description provided for @pluginPlateTitle.
  ///
  /// In en, this message translates to:
  /// **'Car plate'**
  String get pluginPlateTitle;

  /// No description provided for @pluginPlateBody.
  ///
  /// In en, this message translates to:
  /// **'Renew the registration on myRMV. You sign in and pay.'**
  String get pluginPlateBody;

  /// No description provided for @pluginRmvTitle.
  ///
  /// In en, this message translates to:
  /// **'Massachusetts RMV'**
  String get pluginRmvTitle;

  /// No description provided for @pluginRmvBody.
  ///
  /// In en, this message translates to:
  /// **'Renew the license, book an appointment, and open myRMV.'**
  String get pluginRmvBody;

  /// No description provided for @pluginRmvPrompt.
  ///
  /// In en, this message translates to:
  /// **'I want to renew my driver\'s license at the RMV.'**
  String get pluginRmvPrompt;

  /// No description provided for @pluginDmvTitle.
  ///
  /// In en, this message translates to:
  /// **'Your state\'s DMV'**
  String get pluginDmvTitle;

  /// No description provided for @pluginDmvBody.
  ///
  /// In en, this message translates to:
  /// **'Renewal and the official DMV site for {state}.'**
  String pluginDmvBody(String state);

  /// No description provided for @pluginDmvPrompt.
  ///
  /// In en, this message translates to:
  /// **'I want to renew my driver\'s license in my state.'**
  String get pluginDmvPrompt;

  /// No description provided for @pluginMasshealthBody.
  ///
  /// In en, this message translates to:
  /// **'Application, renewal, and the official phone number.'**
  String get pluginMasshealthBody;

  /// No description provided for @pluginMasshealthPrompt.
  ///
  /// In en, this message translates to:
  /// **'I need help with MassHealth.'**
  String get pluginMasshealthPrompt;

  /// No description provided for @pluginHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Health insurance'**
  String get pluginHealthTitle;

  /// No description provided for @pluginHealthBody.
  ///
  /// In en, this message translates to:
  /// **'The program name changes in each state. I help you find the official site.'**
  String get pluginHealthBody;

  /// No description provided for @pluginHealthPrompt.
  ///
  /// In en, this message translates to:
  /// **'I need help with my state\'s health insurance.'**
  String get pluginHealthPrompt;

  /// No description provided for @pluginMychartBody.
  ///
  /// In en, this message translates to:
  /// **'Find your hospital portal and prepare the call.'**
  String get pluginMychartBody;

  /// No description provided for @pluginMychartPrompt.
  ///
  /// In en, this message translates to:
  /// **'I need to sign in to MyChart.'**
  String get pluginMychartPrompt;

  /// No description provided for @pluginClinicTitle.
  ///
  /// In en, this message translates to:
  /// **'Clinic'**
  String get pluginClinicTitle;

  /// No description provided for @pluginClinicBody.
  ///
  /// In en, this message translates to:
  /// **'Book a visit and ask for an interpreter.'**
  String get pluginClinicBody;

  /// No description provided for @pluginClinicPrompt.
  ///
  /// In en, this message translates to:
  /// **'I need to book a clinic appointment.'**
  String get pluginClinicPrompt;

  /// No description provided for @pluginFormsTitle.
  ///
  /// In en, this message translates to:
  /// **'Forms'**
  String get pluginFormsTitle;

  /// No description provided for @pluginFormsBody.
  ///
  /// In en, this message translates to:
  /// **'Understand fields without sending documents in this chat.'**
  String get pluginFormsBody;

  /// No description provided for @suggestPlate.
  ///
  /// In en, this message translates to:
  /// **'I want to renew my car plate.'**
  String get suggestPlate;

  /// No description provided for @suggestLicense.
  ///
  /// In en, this message translates to:
  /// **'I want to renew my driver\'s license at the RMV.'**
  String get suggestLicense;

  /// No description provided for @suggestClinic.
  ///
  /// In en, this message translates to:
  /// **'I need to book a clinic appointment.'**
  String get suggestClinic;

  /// No description provided for @suggestMychart.
  ///
  /// In en, this message translates to:
  /// **'I need to sign in to MyChart.'**
  String get suggestMychart;

  /// No description provided for @suggestUscis.
  ///
  /// In en, this message translates to:
  /// **'I want to see my USCIS case status.'**
  String get suggestUscis;

  /// No description provided for @prepareRenewal.
  ///
  /// In en, this message translates to:
  /// **'Prepare renewal'**
  String get prepareRenewal;

  /// No description provided for @callRmv.
  ///
  /// In en, this message translates to:
  /// **'Call the RMV'**
  String get callRmv;

  /// No description provided for @openMyRmv.
  ///
  /// In en, this message translates to:
  /// **'Open myRMV'**
  String get openMyRmv;

  /// No description provided for @formTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare the renewal'**
  String get formTitle;

  /// No description provided for @formIntro.
  ///
  /// In en, this message translates to:
  /// **'Fill in only what you need to arrive prepared. You sign in on the official site yourself and submit the request.'**
  String get formIntro;

  /// No description provided for @rmvPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Elpis does not ask for a password, full license number, or Social Security Number. You type those only on the RMV site.'**
  String get rmvPrivacyNote;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @cityMa.
  ///
  /// In en, this message translates to:
  /// **'City in Massachusetts'**
  String get cityMa;

  /// No description provided for @licenseExpires.
  ///
  /// In en, this message translates to:
  /// **'License expiration'**
  String get licenseExpires;

  /// No description provided for @hasMassgovAccount.
  ///
  /// In en, this message translates to:
  /// **'Do you already have a MyMassGov account?'**
  String get hasMassgovAccount;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @unsure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get unsure;

  /// No description provided for @wantRealId.
  ///
  /// In en, this message translates to:
  /// **'I want REAL ID'**
  String get wantRealId;

  /// No description provided for @keepCurrentLicense.
  ///
  /// In en, this message translates to:
  /// **'Keep the current license'**
  String get keepCurrentLicense;

  /// No description provided for @documentsYouHave.
  ///
  /// In en, this message translates to:
  /// **'Documents you already have'**
  String get documentsYouHave;

  /// No description provided for @docId.
  ///
  /// In en, this message translates to:
  /// **'Photo ID or passport'**
  String get docId;

  /// No description provided for @docAddress.
  ///
  /// In en, this message translates to:
  /// **'Two proofs of address'**
  String get docAddress;

  /// No description provided for @docLicense.
  ///
  /// In en, this message translates to:
  /// **'Current license'**
  String get docLicense;

  /// No description provided for @savePacket.
  ///
  /// In en, this message translates to:
  /// **'Build the packet'**
  String get savePacket;

  /// No description provided for @packetTitleRmv.
  ///
  /// In en, this message translates to:
  /// **'Your myRMV packet'**
  String get packetTitleRmv;

  /// No description provided for @packetIntro.
  ///
  /// In en, this message translates to:
  /// **'Use this list on the official site. Login and submission stay with you.'**
  String get packetIntro;

  /// No description provided for @openOfficialRmv.
  ///
  /// In en, this message translates to:
  /// **'Open the official RMV site'**
  String get openOfficialRmv;

  /// No description provided for @callTitleRmv.
  ///
  /// In en, this message translates to:
  /// **'Call the RMV'**
  String get callTitleRmv;

  /// No description provided for @callIntroRmv.
  ///
  /// In en, this message translates to:
  /// **'The call goes from your phone to the official number. Elpis does not take over the phone and does not speak for you.'**
  String get callIntroRmv;

  /// No description provided for @practiceCall.
  ///
  /// In en, this message translates to:
  /// **'Practice the call'**
  String get practiceCall;

  /// No description provided for @dialNow.
  ///
  /// In en, this message translates to:
  /// **'Call now'**
  String get dialNow;

  /// No description provided for @copyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get copyNumber;

  /// No description provided for @numberCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get numberCopied;

  /// No description provided for @practiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Call practice'**
  String get practiceTitle;

  /// No description provided for @rmvSays.
  ///
  /// In en, this message translates to:
  /// **'The RMV says'**
  String get rmvSays;

  /// No description provided for @youSay.
  ///
  /// In en, this message translates to:
  /// **'You say'**
  String get youSay;

  /// No description provided for @nextLine.
  ///
  /// In en, this message translates to:
  /// **'Next line'**
  String get nextLine;

  /// No description provided for @practiceDone.
  ///
  /// In en, this message translates to:
  /// **'Practice finished. When you are ready, call from your phone.'**
  String get practiceDone;

  /// No description provided for @cannotOpen.
  ///
  /// In en, this message translates to:
  /// **'I could not open this on this device. Copy the link or the number.'**
  String get cannotOpen;

  /// No description provided for @prepareAppointment.
  ///
  /// In en, this message translates to:
  /// **'Prepare the appointment'**
  String get prepareAppointment;

  /// No description provided for @alreadyHaveMassgov.
  ///
  /// In en, this message translates to:
  /// **'You already have a MyMassGov account.'**
  String get alreadyHaveMassgov;

  /// No description provided for @createMassgovBeforeRenew.
  ///
  /// In en, this message translates to:
  /// **'Create a personal MyMassGov account on the official site before renewing.'**
  String get createMassgovBeforeRenew;

  /// No description provided for @confirmMassgovWhenOpen.
  ///
  /// In en, this message translates to:
  /// **'Confirm whether you already have a MyMassGov account when you open the site.'**
  String get confirmMassgovWhenOpen;

  /// No description provided for @realIdPacket.
  ///
  /// In en, this message translates to:
  /// **'You will ask for REAL ID. Start online and finish in person with the documents.'**
  String get realIdPacket;

  /// No description provided for @standardRenewalPacket.
  ///
  /// In en, this message translates to:
  /// **'Standard renewal, or existing REAL ID, if the RMV allows it online.'**
  String get standardRenewalPacket;

  /// No description provided for @openMyRmvRenewLicense.
  ///
  /// In en, this message translates to:
  /// **'Open mass.gov/myRMV, sign in yourself, and choose Renew My Driver’s License.'**
  String get openMyRmvRenewLicense;

  /// No description provided for @typeSensitiveOnRmv.
  ///
  /// In en, this message translates to:
  /// **'Type your date of birth, license number, and last 4 SSN digits there. Do not save them in Elpis.'**
  String get typeSensitiveOnRmv;

  /// No description provided for @payOnOfficialSite.
  ///
  /// In en, this message translates to:
  /// **'Pay the fee on the official site and keep the confirmation.'**
  String get payOnOfficialSite;

  /// No description provided for @appointmentIntro.
  ///
  /// In en, this message translates to:
  /// **'In Massachusetts, the RMV appointment starts on myRMV. The site asks for name, email, and phone, then sends a personal link that expires in 24 hours. Elpis prepares the request. You complete the captcha, choose the time, and confirm.'**
  String get appointmentIntro;

  /// No description provided for @cityOrAreaMa.
  ///
  /// In en, this message translates to:
  /// **'City or area in Massachusetts'**
  String get cityOrAreaMa;

  /// No description provided for @whatYouNeedToDo.
  ///
  /// In en, this message translates to:
  /// **'What you need to do'**
  String get whatYouNeedToDo;

  /// No description provided for @licenseOrId.
  ///
  /// In en, this message translates to:
  /// **'License or ID'**
  String get licenseOrId;

  /// No description provided for @firstLicense.
  ///
  /// In en, this message translates to:
  /// **'First license'**
  String get firstLicense;

  /// No description provided for @registrationOrTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration or title'**
  String get registrationOrTitle;

  /// No description provided for @appointmentPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Do not write the full license, SSN, or password here. That stays on the official site.'**
  String get appointmentPrivacy;

  /// No description provided for @whenYouOpenMyRmv.
  ///
  /// In en, this message translates to:
  /// **'When you open myRMV:'**
  String get whenYouOpenMyRmv;

  /// No description provided for @appointmentStepOpen.
  ///
  /// In en, this message translates to:
  /// **'Open mass.gov/myRMV and choose Schedule a Service Center Appointment.'**
  String get appointmentStepOpen;

  /// No description provided for @appointmentStepCaptcha.
  ///
  /// In en, this message translates to:
  /// **'Complete the captcha and enter your name, email, and phone on the official site.'**
  String get appointmentStepCaptcha;

  /// No description provided for @appointmentStepChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose {service}.'**
  String appointmentStepChoose(String service);

  /// No description provided for @appointmentStepCity.
  ///
  /// In en, this message translates to:
  /// **'Prefer offices near {city}. Three options usually open more times.'**
  String appointmentStepCity(String city);

  /// No description provided for @appointmentStepSubmit.
  ///
  /// In en, this message translates to:
  /// **'Review and tap Submit. Without that, the request does not go in.'**
  String get appointmentStepSubmit;

  /// No description provided for @appointmentStepEmail.
  ///
  /// In en, this message translates to:
  /// **'Check email. The personal link expires in 24 hours.'**
  String get appointmentStepEmail;

  /// No description provided for @appointmentWalkIn.
  ///
  /// In en, this message translates to:
  /// **'For many registration services, the RMV also helps without an appointment. People with appointments go first.'**
  String get appointmentWalkIn;

  /// No description provided for @appointmentServiceRegistration.
  ///
  /// In en, this message translates to:
  /// **'the registration or title service, if the site asks for a visit'**
  String get appointmentServiceRegistration;

  /// No description provided for @renewPlateTitle.
  ///
  /// In en, this message translates to:
  /// **'Renew the plate'**
  String get renewPlateTitle;

  /// No description provided for @plateIntro.
  ///
  /// In en, this message translates to:
  /// **'Plate renewal in Massachusetts is usually short: sign in, confirm the vehicle, review the fee, and pay. Elpis prepares those steps. Login, payment, and submission stay on myRMV.'**
  String get plateIntro;

  /// No description provided for @plateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get plateNumber;

  /// No description provided for @insuranceActive.
  ///
  /// In en, this message translates to:
  /// **'The vehicle insurance is active.'**
  String get insuranceActive;

  /// No description provided for @noPendingBlocks.
  ///
  /// In en, this message translates to:
  /// **'There are no pending tickets, excise tax, or EZ-Pass charges.'**
  String get noPendingBlocks;

  /// No description provided for @platePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Do not write the full license or SSN here. That goes only on the official site. The fee depends on the plate type.'**
  String get platePrivacy;

  /// No description provided for @plateStepRenew.
  ///
  /// In en, this message translates to:
  /// **'Choose Renew My Registration. If you do not have a Massachusetts license or ID, use Continue as a guest individual.'**
  String get plateStepRenew;

  /// No description provided for @plateStepUse.
  ///
  /// In en, this message translates to:
  /// **'Use plate {plate} and the plate type.'**
  String plateStepUse(String plate);

  /// No description provided for @plateStepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm the vehicle and the address where it is kept.'**
  String get plateStepConfirm;

  /// No description provided for @plateStepPay.
  ///
  /// In en, this message translates to:
  /// **'Review the official fee and pay yourself.'**
  String get plateStepPay;

  /// No description provided for @plateStepConfirmMail.
  ///
  /// In en, this message translates to:
  /// **'Keep the confirmation. The registration and sticker arrive by mail.'**
  String get plateStepConfirmMail;

  /// No description provided for @preparePlate.
  ///
  /// In en, this message translates to:
  /// **'Prepare the plate'**
  String get preparePlate;

  /// No description provided for @prepareRequest.
  ///
  /// In en, this message translates to:
  /// **'Prepare the request'**
  String get prepareRequest;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @openOfficialSite.
  ///
  /// In en, this message translates to:
  /// **'Open the official site'**
  String get openOfficialSite;

  /// No description provided for @chooseState.
  ///
  /// In en, this message translates to:
  /// **'Choose the state'**
  String get chooseState;

  /// No description provided for @taskPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Elpis does not ask for a password, full document number, or Social Security Number. You type those only on the official site.'**
  String get taskPrivacyNote;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @whatToResolve.
  ///
  /// In en, this message translates to:
  /// **'What you need to resolve'**
  String get whatToResolve;

  /// No description provided for @packetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your packet'**
  String get packetTitle;

  /// No description provided for @searchStates.
  ///
  /// In en, this message translates to:
  /// **'Search state'**
  String get searchStates;

  /// No description provided for @noPhone.
  ///
  /// In en, this message translates to:
  /// **'The official phone is on the state site. Open the site and use that number.'**
  String get noPhone;

  /// No description provided for @theySay.
  ///
  /// In en, this message translates to:
  /// **'They say'**
  String get theySay;

  /// No description provided for @mychartPrepIntro.
  ///
  /// In en, this message translates to:
  /// **'MyChart is each hospital or clinic\'s portal. Note the organization name and what you need. You sign in and submit.'**
  String get mychartPrepIntro;

  /// No description provided for @findMychartSearch.
  ///
  /// In en, this message translates to:
  /// **'Open Find your MyChart and search for your hospital or clinic.'**
  String get findMychartSearch;

  /// No description provided for @signInMychartYourself.
  ///
  /// In en, this message translates to:
  /// **'Sign in yourself with your username. Elpis does not ask for the password.'**
  String get signInMychartYourself;

  /// No description provided for @mychartNoAccount.
  ///
  /// In en, this message translates to:
  /// **'If you do not have an account yet, use the activation code or Sign up on your organization\'s site.'**
  String get mychartNoAccount;

  /// No description provided for @callAboutMychart.
  ///
  /// In en, this message translates to:
  /// **'Call about MyChart'**
  String get callAboutMychart;

  /// No description provided for @mychartCallIntro.
  ///
  /// In en, this message translates to:
  /// **'Each hospital has its own MyChart phone. Use the number on your card or the clinic site. The call comes from your phone.'**
  String get mychartCallIntro;

  /// No description provided for @masshealthPrepIntroTask.
  ///
  /// In en, this message translates to:
  /// **'MassHealth is Massachusetts health insurance. Prepare what you will need. You create the account, sign in, and submit.'**
  String get masshealthPrepIntroTask;

  /// No description provided for @masshealthHaveReady.
  ///
  /// In en, this message translates to:
  /// **'Have income, current insurance, and household information ready.'**
  String get masshealthHaveReady;

  /// No description provided for @masshealthMaLogin.
  ///
  /// In en, this message translates to:
  /// **'If you are under 65, the fastest path is an MA Login account at mahix.org.'**
  String get masshealthMaLogin;

  /// No description provided for @masshealthSsnOfficial.
  ///
  /// In en, this message translates to:
  /// **'Type the SSN and documents only on the official site. Do not save them in Elpis.'**
  String get masshealthSsnOfficial;

  /// No description provided for @masshealthCallAlso.
  ///
  /// In en, this message translates to:
  /// **'You can also call 800-841-2900. An interpreter is available.'**
  String get masshealthCallAlso;

  /// No description provided for @callMasshealth.
  ///
  /// In en, this message translates to:
  /// **'Call MassHealth'**
  String get callMasshealth;

  /// No description provided for @masshealthCallIntro.
  ///
  /// In en, this message translates to:
  /// **'The call goes from your phone to the official MassHealth center. Elpis does not speak for you.'**
  String get masshealthCallIntro;

  /// No description provided for @yourState.
  ///
  /// In en, this message translates to:
  /// **'your state'**
  String get yourState;

  /// No description provided for @stateDmv.
  ///
  /// In en, this message translates to:
  /// **'state DMV'**
  String get stateDmv;

  /// No description provided for @packetState.
  ///
  /// In en, this message translates to:
  /// **'State: {state}'**
  String packetState(String state);

  /// No description provided for @dmvPrepIntroTask.
  ///
  /// In en, this message translates to:
  /// **'Each state has its own DMV. Prepare the request for {state}. You sign in on the official site and submit.'**
  String dmvPrepIntroTask(String state);

  /// No description provided for @openAgencySite.
  ///
  /// In en, this message translates to:
  /// **'Open the official site for {agency}.'**
  String openAgencySite(String agency);

  /// No description provided for @dmvSignInYourself.
  ///
  /// In en, this message translates to:
  /// **'Sign in yourself if the state asks for an account. Elpis does not ask for the password.'**
  String get dmvSignInYourself;

  /// No description provided for @dmvConfirmOnline.
  ///
  /// In en, this message translates to:
  /// **'Confirm on the site whether you can renew online or need an appointment.'**
  String get dmvConfirmOnline;

  /// No description provided for @callDmv.
  ///
  /// In en, this message translates to:
  /// **'Call the DMV'**
  String get callDmv;

  /// No description provided for @dmvCallIntro.
  ///
  /// In en, this message translates to:
  /// **'The phone number changes in each state. Open the official site and call from your phone.'**
  String get dmvCallIntro;

  /// No description provided for @profileUsing.
  ///
  /// In en, this message translates to:
  /// **'I am using your profile: {country}.'**
  String profileUsing(String country);

  /// No description provided for @dmvOtherLead.
  ///
  /// In en, this message translates to:
  /// **'Let\'s handle this at the {state} DMV. Each state has its own site and rules.'**
  String dmvOtherLead(String state);

  /// No description provided for @scriptIntro.
  ///
  /// In en, this message translates to:
  /// **'Here is the English script. You can read it as is, or change what is in brackets.'**
  String get scriptIntro;

  /// No description provided for @scriptFromPrevious.
  ///
  /// In en, this message translates to:
  /// **'This is the English script from the previous conversation.'**
  String get scriptFromPrevious;

  /// No description provided for @countryBR.
  ///
  /// In en, this message translates to:
  /// **'Brazil'**
  String get countryBR;

  /// No description provided for @countryPT.
  ///
  /// In en, this message translates to:
  /// **'Portugal'**
  String get countryPT;

  /// No description provided for @countryCV.
  ///
  /// In en, this message translates to:
  /// **'Cabo Verde'**
  String get countryCV;

  /// No description provided for @countryAO.
  ///
  /// In en, this message translates to:
  /// **'Angola'**
  String get countryAO;

  /// No description provided for @countryUS.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get countryUS;

  /// No description provided for @countryMX.
  ///
  /// In en, this message translates to:
  /// **'Mexico'**
  String get countryMX;

  /// No description provided for @countryPR.
  ///
  /// In en, this message translates to:
  /// **'Puerto Rico'**
  String get countryPR;

  /// No description provided for @countryDO.
  ///
  /// In en, this message translates to:
  /// **'Dominican Republic'**
  String get countryDO;

  /// No description provided for @countrySV.
  ///
  /// In en, this message translates to:
  /// **'El Salvador'**
  String get countrySV;

  /// No description provided for @countryGT.
  ///
  /// In en, this message translates to:
  /// **'Guatemala'**
  String get countryGT;

  /// No description provided for @countryCO.
  ///
  /// In en, this message translates to:
  /// **'Colombia'**
  String get countryCO;

  /// No description provided for @countryCU.
  ///
  /// In en, this message translates to:
  /// **'Cuba'**
  String get countryCU;

  /// No description provided for @countryES.
  ///
  /// In en, this message translates to:
  /// **'Spain'**
  String get countryES;

  /// No description provided for @dialectCaribbean.
  ///
  /// In en, this message translates to:
  /// **'Caribbean'**
  String get dialectCaribbean;

  /// No description provided for @dialectCentralAmerica.
  ///
  /// In en, this message translates to:
  /// **'Central America'**
  String get dialectCentralAmerica;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon.'**
  String get comingSoon;

  /// No description provided for @calendarConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Calendar'**
  String get calendarConnect;

  /// No description provided for @calendarDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Calendar'**
  String get calendarDisconnect;

  /// No description provided for @calendarConnected.
  ///
  /// In en, this message translates to:
  /// **'Google Calendar is connected.'**
  String get calendarConnected;

  /// No description provided for @calendarDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Google Calendar was disconnected.'**
  String get calendarDisconnected;

  /// No description provided for @calendarConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect Google Calendar. Try again.'**
  String get calendarConnectFailed;

  /// No description provided for @calendarLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load calendar events. Try again.'**
  String get calendarLoadFailed;

  /// No description provided for @calendarEmpty.
  ///
  /// In en, this message translates to:
  /// **'No events in the next 14 days.'**
  String get calendarEmpty;

  /// No description provided for @calendarUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Next 14 days'**
  String get calendarUpcoming;

  /// No description provided for @chatRateLimited.
  ///
  /// In en, this message translates to:
  /// **'There were too many messages this hour. Wait and try again.'**
  String get chatRateLimited;

  /// No description provided for @chatTooLong.
  ///
  /// In en, this message translates to:
  /// **'That message is too long. Shorten it and try again.'**
  String get chatTooLong;

  /// No description provided for @chatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Chat is not available right now. Try again later.'**
  String get chatUnavailable;

  /// No description provided for @chatDuplicate.
  ///
  /// In en, this message translates to:
  /// **'That message was already sent. Write a new one.'**
  String get chatDuplicate;

  /// No description provided for @chatUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue chatting.'**
  String get chatUnauthorized;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @emailConfirmedWelcome.
  ///
  /// In en, this message translates to:
  /// **'Email confirmed, welcome to Elpis'**
  String get emailConfirmedWelcome;

  /// No description provided for @emailConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready. Continue to finish setting up Elpis.'**
  String get emailConfirmedBody;

  /// No description provided for @authLinkExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'This link expired or is not valid'**
  String get authLinkExpiredTitle;

  /// No description provided for @authLinkExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'Ask for a new confirmation email, or sign in if you already confirmed your account.'**
  String get authLinkExpiredBody;

  /// No description provided for @resendConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Resend confirmation email'**
  String get resendConfirmation;

  /// No description provided for @confirmationEmailResent.
  ///
  /// In en, this message translates to:
  /// **'If that account still needs confirmation, we sent a new email.'**
  String get confirmationEmailResent;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose light, dark, Elpis, or follow the system setting.'**
  String get appearanceHelp;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeElpis.
  ///
  /// In en, this message translates to:
  /// **'Elpis'**
  String get themeElpis;

  /// No description provided for @gmailConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect Gmail'**
  String get gmailConnect;

  /// No description provided for @gmailAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow Gmail access'**
  String get gmailAllow;

  /// No description provided for @gmailConnected.
  ///
  /// In en, this message translates to:
  /// **'Gmail is connected. Elpis can read mail and explain a message.'**
  String get gmailConnected;

  /// No description provided for @gmailNeedsScope.
  ///
  /// In en, this message translates to:
  /// **'Google is connected for Calendar. Allow Gmail so Elpis can read recent mail.'**
  String get gmailNeedsScope;

  /// No description provided for @gmailDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Google'**
  String get gmailDisconnect;

  /// No description provided for @gmailSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search mail'**
  String get gmailSearchHint;

  /// No description provided for @gmailSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get gmailSearch;

  /// No description provided for @gmailEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching messages.'**
  String get gmailEmpty;

  /// No description provided for @gmailLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load Gmail. Try again.'**
  String get gmailLoadFailed;

  /// No description provided for @gmailRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent mail'**
  String get gmailRecent;

  /// No description provided for @gmailExplain.
  ///
  /// In en, this message translates to:
  /// **'Explain this email'**
  String get gmailExplain;

  /// No description provided for @gmailExplainPrompt.
  ///
  /// In en, this message translates to:
  /// **'Explain this email: {subject}'**
  String gmailExplainPrompt(String subject);

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… Speak in your language.'**
  String get voiceListening;

  /// No description provided for @voicePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone access was denied. You can still type in your language.'**
  String get voicePermissionDenied;

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input is not available on this device. Please type instead.'**
  String get voiceUnavailable;

  /// No description provided for @voiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get voiceStop;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountHelp.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your Elpis account, conversations, profile, and connected Google Calendar.'**
  String get deleteAccountHelp;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. Your conversations, profile, and connections will be removed.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep account'**
  String get deleteAccountCancel;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the account. Try again.'**
  String get deleteAccountFailed;

  /// No description provided for @deleteAccountBusy.
  ///
  /// In en, this message translates to:
  /// **'Deleting account...'**
  String get deleteAccountBusy;

  /// No description provided for @letterTitle.
  ///
  /// In en, this message translates to:
  /// **'Read a letter'**
  String get letterTitle;

  /// No description provided for @letterBody.
  ///
  /// In en, this message translates to:
  /// **'Photograph or upload an English letter, bill, school form, court date, MassHealth notice, or USCIS notice. Elpis explains it in your language.'**
  String get letterBody;

  /// No description provided for @letterTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get letterTakePhoto;

  /// No description provided for @letterChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get letterChoosePhoto;

  /// No description provided for @letterUploadPdf.
  ///
  /// In en, this message translates to:
  /// **'Upload a PDF'**
  String get letterUploadPdf;

  /// No description provided for @letterWorking.
  ///
  /// In en, this message translates to:
  /// **'Elpis is reading the letter'**
  String get letterWorking;

  /// No description provided for @letterWhatItIs.
  ///
  /// In en, this message translates to:
  /// **'What it is'**
  String get letterWhatItIs;

  /// No description provided for @letterWhoSent.
  ///
  /// In en, this message translates to:
  /// **'Who sent it'**
  String get letterWhoSent;

  /// No description provided for @letterWhatItAsks.
  ///
  /// In en, this message translates to:
  /// **'What it asks'**
  String get letterWhatItAsks;

  /// No description provided for @letterDeadlines.
  ///
  /// In en, this message translates to:
  /// **'Deadlines'**
  String get letterDeadlines;

  /// No description provided for @letterAmounts.
  ///
  /// In en, this message translates to:
  /// **'Amounts'**
  String get letterAmounts;

  /// No description provided for @letterNextSteps.
  ///
  /// In en, this message translates to:
  /// **'Next steps'**
  String get letterNextSteps;

  /// No description provided for @letterCaution.
  ///
  /// In en, this message translates to:
  /// **'This is not legal advice. Verify every deadline on the original letter.'**
  String get letterCaution;

  /// No description provided for @letterAskWhatToDo.
  ///
  /// In en, this message translates to:
  /// **'What should I do first?'**
  String get letterAskWhatToDo;

  /// No description provided for @letterAskDeadline.
  ///
  /// In en, this message translates to:
  /// **'Explain the deadline'**
  String get letterAskDeadline;

  /// No description provided for @letterScanAnother.
  ///
  /// In en, this message translates to:
  /// **'Read another letter'**
  String get letterScanAnother;

  /// No description provided for @letterNeedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to read a letter with Elpis.'**
  String get letterNeedSignIn;

  /// No description provided for @letterFailed.
  ///
  /// In en, this message translates to:
  /// **'Elpis could not read that letter. Try a clearer photo or PDF.'**
  String get letterFailed;

  /// No description provided for @letterTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That file is too large. Use a photo or PDF under 10 MB.'**
  String get letterTooLarge;

  /// No description provided for @letterUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Use a JPEG, PNG, WebP photo, or a PDF.'**
  String get letterUnsupported;

  /// No description provided for @letterRateLimited.
  ///
  /// In en, this message translates to:
  /// **'There were too many letters this hour. Wait and try again.'**
  String get letterRateLimited;

  /// No description provided for @letterUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Letter reading is not available right now. Try again later.'**
  String get letterUnavailable;

  /// No description provided for @letterNoDeadlines.
  ///
  /// In en, this message translates to:
  /// **'No deadline was found on this letter.'**
  String get letterNoDeadlines;

  /// No description provided for @letterNoAmounts.
  ///
  /// In en, this message translates to:
  /// **'No amount was found on this letter.'**
  String get letterNoAmounts;

  /// No description provided for @letterFollowUpLead.
  ///
  /// In en, this message translates to:
  /// **'I photographed a letter. Elpis explained it like this:'**
  String get letterFollowUpLead;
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
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
