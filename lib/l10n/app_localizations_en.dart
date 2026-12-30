// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Elpis';

  @override
  String get tagline => 'Your calm guide to life in the US';

  @override
  String get emptyTitle => 'How can I help today?';

  @override
  String get emptyBody =>
      'Write in your language. I can help with the RMV, other state DMVs, MyChart, MassHealth, and English phone calls.';

  @override
  String get composerHint => 'Write here';

  @override
  String get send => 'Send';

  @override
  String get history => 'Conversations';

  @override
  String get newChat => 'New conversation';

  @override
  String get historyEmpty => 'Your conversations appear here.';

  @override
  String get nextSteps => 'Next steps';

  @override
  String get englishScript => 'On the call, say';

  @override
  String get copyScript => 'Copy';

  @override
  String get copied => 'Script copied';

  @override
  String get voiceSoon =>
      'Voice is coming soon. For now, type in your language.';

  @override
  String get voice => 'Voice';

  @override
  String get localMode => 'Local assistant';

  @override
  String get connectedMode => 'Connected';

  @override
  String get errorRetry => 'I could not reply just now. Try again.';

  @override
  String get thinking => 'Elpis is thinking';

  @override
  String get tryExample => 'Try an example';

  @override
  String get saveFailed => 'Could not save the conversation. Try again.';

  @override
  String get syncFailed => 'Could not sync conversations. Try again.';

  @override
  String get retry => 'Try again';

  @override
  String get navChat => 'Chat';

  @override
  String get navServices => 'Services';

  @override
  String get navAccounts => 'Accounts';

  @override
  String get navProfile => 'Account';

  @override
  String get accountsAndConnections => 'Accounts and connections';

  @override
  String get myProfile => 'My profile';

  @override
  String get more => 'More';

  @override
  String get skills => 'Skills';

  @override
  String get services => 'Services';

  @override
  String get serverFallback =>
      'The server did not respond. Elpis used the local assistant.';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get onboardingIntro =>
      'Language, country, and state help Elpis understand you.';

  @override
  String get yourAccount => 'Your account';

  @override
  String get yourProfile => 'Your profile';

  @override
  String get signOut => 'Sign out';

  @override
  String get back => 'Back';

  @override
  String get language => 'Language';

  @override
  String get continueLabel => 'Continue';

  @override
  String get enterElpis => 'Enter Elpis';

  @override
  String get whatName => 'What should we call you?';

  @override
  String get nameLabel => 'Name';

  @override
  String get profileStaysPrivate =>
      'This profile stays in your Elpis account. Elpis does not ask for passwords from other sites.';

  @override
  String get whichCountry => 'Which country are you from?';

  @override
  String get countryHelps =>
      'Your country helps Elpis understand the way you speak.';

  @override
  String get whichState => 'Which US state do you live in?';

  @override
  String get stateHelps =>
      'The DMV, insurance, and offices change from state to state.';

  @override
  String get country => 'Country';

  @override
  String get state => 'State';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get settings => 'Settings';

  @override
  String get settingsLanguageHelp =>
      'This language is used everywhere in Elpis. You can change it here.';

  @override
  String get privacy => 'Privacy';

  @override
  String get terms => 'Terms';

  @override
  String get profileSavedHelp =>
      'Elpis keeps this profile in your account. It never asks for passwords from other sites.';

  @override
  String get hello => 'Hello';

  @override
  String helloName(String name) {
    return 'Hello, $name';
  }

  @override
  String get hubIntro =>
      'Choose a skill or a service, or open an official account.';

  @override
  String get talkToElpis => 'Talk to Elpis';

  @override
  String get officialAccounts => 'Official accounts';

  @override
  String get createAccount => 'Create account';

  @override
  String get signIn => 'Sign in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get pleaseWait => 'Please wait...';

  @override
  String get sendLink => 'Send link';

  @override
  String get savePassword => 'Save password';

  @override
  String get forgotPassword => 'Forgot my password';

  @override
  String get invalidEmail => 'Enter a valid email.';

  @override
  String get passwordMin => 'The password needs at least 8 characters.';

  @override
  String get passwordMismatch => 'The passwords do not match.';

  @override
  String get confirmEmailThenSignIn =>
      'Check your email to confirm the account, then sign in.';

  @override
  String get resetEmailSent =>
      'If that account exists, we sent a link to create a new password.';

  @override
  String get createNewPassword => 'Create a new password.';

  @override
  String get resetIntro =>
      'Enter your email and we will send a link to create a new password.';

  @override
  String get signInIntro =>
      'Sign in with your account. Your conversations and profile stay with you.';

  @override
  String get createIntro =>
      'Create your account. Your conversations and profile stay with you.';

  @override
  String get authPrivacy =>
      'Elpis stores the password for this account. It never asks for the RMV, MyChart, MassHealth, or email password.';

  @override
  String get wrongCredentials => 'Incorrect email or password.';

  @override
  String get rateLimited =>
      'There were too many attempts. Wait a moment and try again.';

  @override
  String get confirmEmailFirst => 'Confirm the email before signing in.';

  @override
  String get emailAlreadyRegistered =>
      'That email already has an account. Sign in with it.';

  @override
  String get couldNotComplete => 'Could not finish. Try again.';

  @override
  String get accountsSyncFailed => 'Could not sync accounts. Try again.';

  @override
  String get linkedSaveFailed =>
      'Could not save the connected account. Try again.';

  @override
  String get connectionsIntro =>
      'Some accounts can be connected with official permission. The RMV and DMV cannot. For those, you sign in on the official site and Elpis continues the task when you return.';

  @override
  String get canConnect => 'Can be connected';

  @override
  String get officialSites => 'Official sites';

  @override
  String get sampleConnected =>
      'Sample connected. Real data arrives when official authorization exists.';

  @override
  String get removeSample => 'Remove sample';

  @override
  String get connectSample => 'Connect sample';

  @override
  String get noRealConnectionYet =>
      'There is no real connection in this prototype yet.';

  @override
  String get sampleCalendar => 'Sample: RMV appointment on Tuesday at 10:00.';

  @override
  String get sampleMail =>
      'Sample: the RMV sent the link to choose a date and time. That link expires in 24 hours.';

  @override
  String get start => 'Start';

  @override
  String get uscisOpened =>
      'You opened official Case Status. Come back and say what happened.';

  @override
  String get uscisChecked => 'You checked the status on the official site.';

  @override
  String get uscisBlocked => 'You could not check. Elpis can prepare the call.';

  @override
  String get uscisIdle =>
      'Not started yet. Case Status is public and does not ask for an account.';

  @override
  String get loginOpened =>
      'You opened the official login. Come back and say what happened.';

  @override
  String get loginSignedIn =>
      'You signed in on the official site. Submission stays there.';

  @override
  String get loginBlocked =>
      'You could not sign in. Elpis can prepare the call.';

  @override
  String get loginNoAccount =>
      'There is no account yet. Create it on the official site.';

  @override
  String get loginIdle => 'Not started yet. Login stays on the official site.';

  @override
  String get gmailBody =>
      'Connect Gmail so Elpis can read recent mail and explain a message in your language. You sign in with Google. Elpis never asks for your Gmail password and cannot send or delete mail.';

  @override
  String get outlookBody =>
      'The real connection uses Microsoft authorization. Without that key, Elpis shows a sample of office and clinic emails.';

  @override
  String get yahooBody =>
      'The real connection uses Yahoo authorization. Without that key, Elpis shows a sample of office and clinic notices.';

  @override
  String get calendarBody =>
      'Connect Google Calendar so Elpis can see RMV, clinic, and immigration times for the next 14 days. You sign in with Google. Elpis never asks for your Google password.';

  @override
  String get mychartRecordsBody =>
      'The real records connection uses the hospital\'s official login and Epic registration. Until then, open the portal and come back so Elpis can continue.';

  @override
  String get masshealthRecordsBody =>
      'The official API can share coverage data after MassHealth approves the app. Applications and renewals stay on MA Login.';

  @override
  String get icloudBody =>
      'Apple does not offer email connection for other apps. Use Gmail or Outlook, or paste the notice here in the chat.';

  @override
  String couldNotOpenSite(String url) {
    return 'Could not open the site. Copy this link: $url';
  }

  @override
  String get uscisPublicIntro =>
      'Case Status is public. Elpis does not enter your USCIS account. When you come back, we continue the task here.';

  @override
  String get officialLoginIntro =>
      'Sign-in happens on the official site. Elpis does not receive the password. When you come back, we continue the task here.';

  @override
  String get openOfficialCaseStatus => 'Open official Case Status.';

  @override
  String get openOfficialLogin => 'Open the official login.';

  @override
  String get pasteReceiptYourself => 'Paste the receipt number yourself.';

  @override
  String get signInYourself => 'Sign in yourself.';

  @override
  String get comeBackAndTell => 'Come back to Elpis and tell me what happened.';

  @override
  String get openOfficialCaseStatusButton => 'Open official Case Status';

  @override
  String get openOfficialLoginButton => 'Open official login';

  @override
  String get whenYouReturnChoose =>
      'When you come back from the official site, choose what happened.';

  @override
  String get alreadyCheckedStatus => 'I already checked the status';

  @override
  String get managedToSignIn => 'I signed in';

  @override
  String get couldNotCheck => 'I could not check';

  @override
  String get couldNotSignIn => 'I could not sign in';

  @override
  String get noAccountYet => 'I do not have an account yet';

  @override
  String get openOfficialAccountPage => 'Open the official account page';

  @override
  String get signedInRecorded =>
      'It is recorded that you signed in on the official site. Submission stays there.';

  @override
  String get createMychartAccount =>
      'Create the account on your hospital site or use the activation code. Then come back and tap I signed in.';

  @override
  String get createMasshealthAccount =>
      'If you are under 65, create an MA Login account at mahix.org. Then come back and tap I signed in.';

  @override
  String get createRmvAccount =>
      'Create a personal MyMassGov account and return to myRMV. Then tap I signed in.';

  @override
  String get uscisNoAccountNeeded =>
      'Case Status does not ask for an account. Open the official site, paste the receipt number, and come back.';

  @override
  String get createSsaAccount =>
      'Create or sign in to my Social Security with Login.gov or ID.me. Then come back and tap I signed in.';

  @override
  String get createDmvAccount =>
      'Create the account on the official DMV site. Then come back and tap I signed in.';

  @override
  String get prepareMasshealth => 'Prepare MassHealth';

  @override
  String get masshealthPrepIntro =>
      'You already signed in on the official site. Note what you will do. Submission stays on MA Login.';

  @override
  String get prepareMychart => 'Prepare MyChart';

  @override
  String get mychartPrepIntroSession =>
      'You already found the portal. Note the hospital and what you need. Submission stays on MyChart.';

  @override
  String get prepareUscis => 'Prepare the USCIS case';

  @override
  String get uscisPrepIntro =>
      'Note the type of notice. The receipt number is pasted only on the official site.';

  @override
  String get prepareSsa => 'Prepare Social Security';

  @override
  String get ssaPrepIntro =>
      'You already signed in to my Social Security. Note what you will do. Submission stays on the official site.';

  @override
  String get prepareDmv => 'Prepare the DMV';

  @override
  String get dmvPrepIntroSession =>
      'You already signed in on the official DMV site. Note what you will do. Submission stays on that site.';

  @override
  String packetName(String name) {
    return 'Name: $name';
  }

  @override
  String packetCity(String city) {
    return 'City: $city';
  }

  @override
  String packetRequest(String detail) {
    return 'Request: $detail';
  }

  @override
  String packetExpires(String date) {
    return 'Expires: $date';
  }

  @override
  String get returnMaLogin =>
      'Go back to MA Login and finish the request yourself.';

  @override
  String get doNotWriteSsnOrPassword =>
      'Do not write the SSN or password in Elpis.';

  @override
  String get returnMychart =>
      'Go back to MyChart and finish the request yourself.';

  @override
  String get openCaseStatusPasteReceipt =>
      'Open Case Status and paste the receipt number.';

  @override
  String get unclearNoticeBringToElpis =>
      'If the notice is not clear, bring the text to Elpis.';

  @override
  String get returnSsa =>
      'Go back to my Social Security and finish the request yourself.';

  @override
  String get doNotWriteSsn => 'Do not write the SSN in Elpis.';

  @override
  String get returnDmv =>
      'Go back to the DMV site and finish the request yourself.';

  @override
  String get askHelpSigningIn => 'Ask for help signing in';

  @override
  String get callFromYourPhone =>
      'The call comes from your phone. Elpis does not speak for you.';

  @override
  String get skillCallTitle => 'Prepare a call';

  @override
  String get skillCallBody =>
      'Build what to say in English, in your own way of speaking.';

  @override
  String get skillCallPrompt => 'Prepare the English call.';

  @override
  String get skillInterpreterTitle => 'Ask for an interpreter';

  @override
  String get skillInterpreterBody =>
      'Shows how to ask for help in your language during the appointment.';

  @override
  String get skillInterpreterPrompt => 'How do I ask for an interpreter?';

  @override
  String get skillPlateTitle => 'Renew the plate';

  @override
  String get skillPlateBody =>
      'Prepares the short myRMV renewal. You sign in and pay.';

  @override
  String get skillPlatePrompt => 'I want to renew my car plate.';

  @override
  String get skillAppointmentTitle => 'Book an RMV appointment';

  @override
  String get skillAppointmentBody =>
      'Prepares the request. The appointment and email link stay on myRMV.';

  @override
  String get skillAppointmentPrompt => 'I need to book an RMV appointment.';

  @override
  String get skillUscisTitle => 'USCIS case status';

  @override
  String get skillUscisBody =>
      'Opens official Case Status and explains the notice.';

  @override
  String get skillUscisPrompt => 'I want to see my USCIS case status.';

  @override
  String get skillFormsTitle => 'Understand a form';

  @override
  String get skillFormsBody =>
      'Explains the fields without asking for full document numbers.';

  @override
  String get skillFormsPrompt => 'I need help with a form.';

  @override
  String get pluginPlateTitle => 'Car plate';

  @override
  String get pluginPlateBody =>
      'Renew the registration on myRMV. You sign in and pay.';

  @override
  String get pluginRmvTitle => 'Massachusetts RMV';

  @override
  String get pluginRmvBody =>
      'Renew the license, book an appointment, and open myRMV.';

  @override
  String get pluginRmvPrompt =>
      'I want to renew my driver\'s license at the RMV.';

  @override
  String get pluginDmvTitle => 'Your state\'s DMV';

  @override
  String pluginDmvBody(String state) {
    return 'Renewal and the official DMV site for $state.';
  }

  @override
  String get pluginDmvPrompt =>
      'I want to renew my driver\'s license in my state.';

  @override
  String get pluginMasshealthBody =>
      'Application, renewal, and the official phone number.';

  @override
  String get pluginMasshealthPrompt => 'I need help with MassHealth.';

  @override
  String get pluginHealthTitle => 'Health insurance';

  @override
  String get pluginHealthBody =>
      'The program name changes in each state. I help you find the official site.';

  @override
  String get pluginHealthPrompt =>
      'I need help with my state\'s health insurance.';

  @override
  String get pluginMychartBody =>
      'Find your hospital portal and prepare the call.';

  @override
  String get pluginMychartPrompt => 'I need to sign in to MyChart.';

  @override
  String get pluginClinicTitle => 'Clinic';

  @override
  String get pluginClinicBody => 'Book a visit and ask for an interpreter.';

  @override
  String get pluginClinicPrompt => 'I need to book a clinic appointment.';

  @override
  String get pluginFormsTitle => 'Forms';

  @override
  String get pluginFormsBody =>
      'Understand fields without sending documents in this chat.';

  @override
  String get suggestPlate => 'I want to renew my car plate.';

  @override
  String get suggestLicense =>
      'I want to renew my driver\'s license at the RMV.';

  @override
  String get suggestClinic => 'I need to book a clinic appointment.';

  @override
  String get suggestMychart => 'I need to sign in to MyChart.';

  @override
  String get suggestUscis => 'I want to see my USCIS case status.';

  @override
  String get prepareRenewal => 'Prepare renewal';

  @override
  String get callRmv => 'Call the RMV';

  @override
  String get openMyRmv => 'Open myRMV';

  @override
  String get formTitle => 'Prepare the renewal';

  @override
  String get formIntro =>
      'Fill in only what you need to arrive prepared. You sign in on the official site yourself and submit the request.';

  @override
  String get rmvPrivacyNote =>
      'Elpis does not ask for a password, full license number, or Social Security Number. You type those only on the RMV site.';

  @override
  String get fullName => 'Full name';

  @override
  String get cityMa => 'City in Massachusetts';

  @override
  String get licenseExpires => 'License expiration';

  @override
  String get hasMassgovAccount => 'Do you already have a MyMassGov account?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get unsure => 'Not sure';

  @override
  String get wantRealId => 'I want REAL ID';

  @override
  String get keepCurrentLicense => 'Keep the current license';

  @override
  String get documentsYouHave => 'Documents you already have';

  @override
  String get docId => 'Photo ID or passport';

  @override
  String get docAddress => 'Two proofs of address';

  @override
  String get docLicense => 'Current license';

  @override
  String get savePacket => 'Build the packet';

  @override
  String get packetTitleRmv => 'Your myRMV packet';

  @override
  String get packetIntro =>
      'Use this list on the official site. Login and submission stay with you.';

  @override
  String get openOfficialRmv => 'Open the official RMV site';

  @override
  String get callTitleRmv => 'Call the RMV';

  @override
  String get callIntroRmv =>
      'The call goes from your phone to the official number. Elpis does not take over the phone and does not speak for you.';

  @override
  String get practiceCall => 'Practice the call';

  @override
  String get dialNow => 'Call now';

  @override
  String get copyNumber => 'Copy number';

  @override
  String get numberCopied => 'Number copied';

  @override
  String get practiceTitle => 'Call practice';

  @override
  String get rmvSays => 'The RMV says';

  @override
  String get youSay => 'You say';

  @override
  String get nextLine => 'Next line';

  @override
  String get practiceDone =>
      'Practice finished. When you are ready, call from your phone.';

  @override
  String get cannotOpen =>
      'I could not open this on this device. Copy the link or the number.';

  @override
  String get prepareAppointment => 'Prepare the appointment';

  @override
  String get alreadyHaveMassgov => 'You already have a MyMassGov account.';

  @override
  String get createMassgovBeforeRenew =>
      'Create a personal MyMassGov account on the official site before renewing.';

  @override
  String get confirmMassgovWhenOpen =>
      'Confirm whether you already have a MyMassGov account when you open the site.';

  @override
  String get realIdPacket =>
      'You will ask for REAL ID. Start online and finish in person with the documents.';

  @override
  String get standardRenewalPacket =>
      'Standard renewal, or existing REAL ID, if the RMV allows it online.';

  @override
  String get openMyRmvRenewLicense =>
      'Open mass.gov/myRMV, sign in yourself, and choose Renew My Driver’s License.';

  @override
  String get typeSensitiveOnRmv =>
      'Type your date of birth, license number, and last 4 SSN digits there. Do not save them in Elpis.';

  @override
  String get payOnOfficialSite =>
      'Pay the fee on the official site and keep the confirmation.';

  @override
  String get appointmentIntro =>
      'In Massachusetts, the RMV appointment starts on myRMV. The site asks for name, email, and phone, then sends a personal link that expires in 24 hours. Elpis prepares the request. You complete the captcha, choose the time, and confirm.';

  @override
  String get cityOrAreaMa => 'City or area in Massachusetts';

  @override
  String get whatYouNeedToDo => 'What you need to do';

  @override
  String get licenseOrId => 'License or ID';

  @override
  String get firstLicense => 'First license';

  @override
  String get registrationOrTitle => 'Registration or title';

  @override
  String get appointmentPrivacy =>
      'Do not write the full license, SSN, or password here. That stays on the official site.';

  @override
  String get whenYouOpenMyRmv => 'When you open myRMV:';

  @override
  String get appointmentStepOpen =>
      'Open mass.gov/myRMV and choose Schedule a Service Center Appointment.';

  @override
  String get appointmentStepCaptcha =>
      'Complete the captcha and enter your name, email, and phone on the official site.';

  @override
  String appointmentStepChoose(String service) {
    return 'Choose $service.';
  }

  @override
  String appointmentStepCity(String city) {
    return 'Prefer offices near $city. Three options usually open more times.';
  }

  @override
  String get appointmentStepSubmit =>
      'Review and tap Submit. Without that, the request does not go in.';

  @override
  String get appointmentStepEmail =>
      'Check email. The personal link expires in 24 hours.';

  @override
  String get appointmentWalkIn =>
      'For many registration services, the RMV also helps without an appointment. People with appointments go first.';

  @override
  String get appointmentServiceRegistration =>
      'the registration or title service, if the site asks for a visit';

  @override
  String get renewPlateTitle => 'Renew the plate';

  @override
  String get plateIntro =>
      'Plate renewal in Massachusetts is usually short: sign in, confirm the vehicle, review the fee, and pay. Elpis prepares those steps. Login, payment, and submission stay on myRMV.';

  @override
  String get plateNumber => 'Plate number';

  @override
  String get insuranceActive => 'The vehicle insurance is active.';

  @override
  String get noPendingBlocks =>
      'There are no pending tickets, excise tax, or EZ-Pass charges.';

  @override
  String get platePrivacy =>
      'Do not write the full license or SSN here. That goes only on the official site. The fee depends on the plate type.';

  @override
  String get plateStepRenew =>
      'Choose Renew My Registration. If you do not have a Massachusetts license or ID, use Continue as a guest individual.';

  @override
  String plateStepUse(String plate) {
    return 'Use plate $plate and the plate type.';
  }

  @override
  String get plateStepConfirm =>
      'Confirm the vehicle and the address where it is kept.';

  @override
  String get plateStepPay => 'Review the official fee and pay yourself.';

  @override
  String get plateStepConfirmMail =>
      'Keep the confirmation. The registration and sticker arrive by mail.';

  @override
  String get preparePlate => 'Prepare the plate';

  @override
  String get prepareRequest => 'Prepare the request';

  @override
  String get call => 'Call';

  @override
  String get openOfficialSite => 'Open the official site';

  @override
  String get chooseState => 'Choose the state';

  @override
  String get taskPrivacyNote =>
      'Elpis does not ask for a password, full document number, or Social Security Number. You type those only on the official site.';

  @override
  String get city => 'City';

  @override
  String get whatToResolve => 'What you need to resolve';

  @override
  String get packetTitle => 'Your packet';

  @override
  String get searchStates => 'Search state';

  @override
  String get noPhone =>
      'The official phone is on the state site. Open the site and use that number.';

  @override
  String get theySay => 'They say';

  @override
  String get mychartPrepIntro =>
      'MyChart is each hospital or clinic\'s portal. Note the organization name and what you need. You sign in and submit.';

  @override
  String get findMychartSearch =>
      'Open Find your MyChart and search for your hospital or clinic.';

  @override
  String get signInMychartYourself =>
      'Sign in yourself with your username. Elpis does not ask for the password.';

  @override
  String get mychartNoAccount =>
      'If you do not have an account yet, use the activation code or Sign up on your organization\'s site.';

  @override
  String get callAboutMychart => 'Call about MyChart';

  @override
  String get mychartCallIntro =>
      'Each hospital has its own MyChart phone. Use the number on your card or the clinic site. The call comes from your phone.';

  @override
  String get masshealthPrepIntroTask =>
      'MassHealth is Massachusetts health insurance. Prepare what you will need. You create the account, sign in, and submit.';

  @override
  String get masshealthHaveReady =>
      'Have income, current insurance, and household information ready.';

  @override
  String get masshealthMaLogin =>
      'If you are under 65, the fastest path is an MA Login account at mahix.org.';

  @override
  String get masshealthSsnOfficial =>
      'Type the SSN and documents only on the official site. Do not save them in Elpis.';

  @override
  String get masshealthCallAlso =>
      'You can also call 800-841-2900. An interpreter is available.';

  @override
  String get callMasshealth => 'Call MassHealth';

  @override
  String get masshealthCallIntro =>
      'The call goes from your phone to the official MassHealth center. Elpis does not speak for you.';

  @override
  String get yourState => 'your state';

  @override
  String get stateDmv => 'state DMV';

  @override
  String packetState(String state) {
    return 'State: $state';
  }

  @override
  String dmvPrepIntroTask(String state) {
    return 'Each state has its own DMV. Prepare the request for $state. You sign in on the official site and submit.';
  }

  @override
  String openAgencySite(String agency) {
    return 'Open the official site for $agency.';
  }

  @override
  String get dmvSignInYourself =>
      'Sign in yourself if the state asks for an account. Elpis does not ask for the password.';

  @override
  String get dmvConfirmOnline =>
      'Confirm on the site whether you can renew online or need an appointment.';

  @override
  String get callDmv => 'Call the DMV';

  @override
  String get dmvCallIntro =>
      'The phone number changes in each state. Open the official site and call from your phone.';

  @override
  String profileUsing(String country) {
    return 'I am using your profile: $country.';
  }

  @override
  String dmvOtherLead(String state) {
    return 'Let\'s handle this at the $state DMV. Each state has its own site and rules.';
  }

  @override
  String get scriptIntro =>
      'Here is the English script. You can read it as is, or change what is in brackets.';

  @override
  String get scriptFromPrevious =>
      'This is the English script from the previous conversation.';

  @override
  String get countryBR => 'Brazil';

  @override
  String get countryPT => 'Portugal';

  @override
  String get countryCV => 'Cabo Verde';

  @override
  String get countryAO => 'Angola';

  @override
  String get countryUS => 'United States';

  @override
  String get countryMX => 'Mexico';

  @override
  String get countryPR => 'Puerto Rico';

  @override
  String get countryDO => 'Dominican Republic';

  @override
  String get countrySV => 'El Salvador';

  @override
  String get countryGT => 'Guatemala';

  @override
  String get countryCO => 'Colombia';

  @override
  String get countryCU => 'Cuba';

  @override
  String get countryES => 'Spain';

  @override
  String get dialectCaribbean => 'Caribbean';

  @override
  String get dialectCentralAmerica => 'Central America';

  @override
  String get comingSoon => 'Coming soon.';

  @override
  String get calendarConnect => 'Connect Google Calendar';

  @override
  String get calendarDisconnect => 'Disconnect Calendar';

  @override
  String get calendarConnected => 'Google Calendar is connected.';

  @override
  String get calendarDisconnected => 'Google Calendar was disconnected.';

  @override
  String get calendarConnectFailed =>
      'Could not connect Google Calendar. Try again.';

  @override
  String get calendarLoadFailed => 'Could not load calendar events. Try again.';

  @override
  String get calendarEmpty => 'No events in the next 14 days.';

  @override
  String get calendarUpcoming => 'Next 14 days';

  @override
  String get chatRateLimited =>
      'There were too many messages this hour. Wait and try again.';

  @override
  String get chatTooLong =>
      'That message is too long. Shorten it and try again.';

  @override
  String get chatUnavailable =>
      'Chat is not available right now. Try again later.';

  @override
  String get chatDuplicate => 'That message was already sent. Write a new one.';

  @override
  String get chatUnauthorized => 'Sign in again to continue chatting.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get newPassword => 'New password';

  @override
  String get emailConfirmedWelcome => 'Email confirmed, welcome to Elpis';

  @override
  String get emailConfirmedBody =>
      'Your account is ready. Continue to finish setting up Elpis.';

  @override
  String get authLinkExpiredTitle => 'This link expired or is not valid';

  @override
  String get authLinkExpiredBody =>
      'Ask for a new confirmation email, or sign in if you already confirmed your account.';

  @override
  String get resendConfirmation => 'Resend confirmation email';

  @override
  String get confirmationEmailResent =>
      'If that account still needs confirmation, we sent a new email.';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceHelp =>
      'Choose light, dark, Elpis, or follow the system setting.';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeElpis => 'Elpis';

  @override
  String get gmailConnect => 'Connect Gmail';

  @override
  String get gmailAllow => 'Allow Gmail access';

  @override
  String get gmailConnected =>
      'Gmail is connected. Elpis can read mail and explain a message.';

  @override
  String get gmailNeedsScope =>
      'Google is connected for Calendar. Allow Gmail so Elpis can read recent mail.';

  @override
  String get gmailDisconnect => 'Disconnect Google';

  @override
  String get gmailSearchHint => 'Search mail';

  @override
  String get gmailSearch => 'Search';

  @override
  String get gmailEmpty => 'No matching messages.';

  @override
  String get gmailLoadFailed => 'Could not load Gmail. Try again.';

  @override
  String get gmailRecent => 'Recent mail';

  @override
  String get gmailExplain => 'Explain this email';

  @override
  String gmailExplainPrompt(String subject) {
    return 'Explain this email: $subject';
  }

  @override
  String get voiceListening => 'Listening… Speak in your language.';

  @override
  String get voicePermissionDenied =>
      'Microphone access was denied. You can still type in your language.';

  @override
  String get voiceUnavailable =>
      'Voice input is not available on this device. Please type instead.';

  @override
  String get voiceStop => 'Stop listening';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountHelp =>
      'This permanently deletes your Elpis account, conversations, profile, and connected Google Calendar.';

  @override
  String get deleteAccountConfirmTitle => 'Delete this account?';

  @override
  String get deleteAccountConfirmBody =>
      'This cannot be undone. Your conversations, profile, and connections will be removed.';

  @override
  String get deleteAccountConfirm => 'Delete account';

  @override
  String get deleteAccountCancel => 'Keep account';

  @override
  String get deleteAccountFailed => 'Could not delete the account. Try again.';

  @override
  String get deleteAccountBusy => 'Deleting account...';

  @override
  String get letterTitle => 'Read a letter';

  @override
  String get letterBody =>
      'Photograph or upload an English letter, bill, school form, court date, MassHealth notice, or USCIS notice. Elpis explains it in your language.';

  @override
  String get letterTakePhoto => 'Take a photo';

  @override
  String get letterChoosePhoto => 'Choose a photo';

  @override
  String get letterUploadPdf => 'Upload a PDF';

  @override
  String get letterWorking => 'Elpis is reading the letter';

  @override
  String get letterWhatItIs => 'What it is';

  @override
  String get letterWhoSent => 'Who sent it';

  @override
  String get letterWhatItAsks => 'What it asks';

  @override
  String get letterDeadlines => 'Deadlines';

  @override
  String get letterAmounts => 'Amounts';

  @override
  String get letterNextSteps => 'Next steps';

  @override
  String get letterCaution =>
      'This is not legal advice. Verify every deadline on the original letter.';

  @override
  String get letterAskWhatToDo => 'What should I do first?';

  @override
  String get letterAskDeadline => 'Explain the deadline';

  @override
  String get letterScanAnother => 'Read another letter';

  @override
  String get letterNeedSignIn => 'Sign in to read a letter with Elpis.';

  @override
  String get letterFailed =>
      'Elpis could not read that letter. Try a clearer photo or PDF.';

  @override
  String get letterTooLarge =>
      'That file is too large. Use a photo or PDF under 10 MB.';

  @override
  String get letterUnsupported => 'Use a JPEG, PNG, WebP photo, or a PDF.';

  @override
  String get letterRateLimited =>
      'There were too many letters this hour. Wait and try again.';

  @override
  String get letterUnavailable =>
      'Letter reading is not available right now. Try again later.';

  @override
  String get letterNoDeadlines => 'No deadline was found on this letter.';

  @override
  String get letterNoAmounts => 'No amount was found on this letter.';

  @override
  String get letterFollowUpLead =>
      'I photographed a letter. Elpis explained it like this:';
}
