# Deployment Docs

This app is designed to be deployed in the Apple App Store and the Google Play Store. This document outlines how to deploy to each platform, and common issues that may be encountered during this process. Before reading this document, please read the [developer documentation](docs/development-guide/README.md) to ensure that you are able to run the program locally and test before attempting to deploy. 

## Prerequisites

Before allowing any version of the repository to be deployed on any platform, please ensure that any debugging infrastructure hard-coded into the repository is removed. This is crucial for avoiding security vulnerabilities. `debugPrints` are fine to stay, as they will not show up in the final product for end users. However, any `methodTracing()` calls must be removed before deployment. In addition, since this app uses a variety of flutter packages and therefore has many dependencies, it's good practice to review the [pubspec.yaml](/baby_words_tracker/pubspec.yaml) file to ensure there are no unused packages that are still listed. 

In addition, please ensure that all URLs are up to date and usable. This app requires use of 3 urls: a [qualtrics survey](/baby_words_tracker/lib/pages/onboarding/survey_page.dart), a [privacy policy site](/baby_words_tracker/lib/util/policies_and_consent/privacy_policy_information.dart), and a [DocuSign consent form](/baby_words_tracker/lib/util/policies_and_consent/consent_form_information.dart)* that are required to use the app. While changes can be made to these external sites without the explicit URL changing, it’s best practice to double check them before deploying. Most of these links will be found in the onboarding section of the repository.

On redeployments, ensure that you provide an appropriate version number. Ensure that version numbers for both apple and android development stay consistent. In the case they don't stay consistent (say, gradle versioning forces you to update android sooner than apple) then write down the reason why to announce to users and to document for the sponsor.

Finally, ensure that your team has ample screenshots of the app in its current condition, and that you have some textual information about the app (i.e. a brief synopsis of the app) to use as marketing materials for your app on whichever app store you use. 

**as of Nov. 2026, the docusign powerform is not in production, and is on hold until an IRB number is provided. the URL may need to be changed once the form is sent to production.*

## External Services and Keys

This repository does not require any private API keys. The only keys that must be managed are the Firebase API keys. **these are meant to be public, and they do not need to be hidden**. Firebase makes their keys public on purpose, and they do not need to be changed. More information on API keys can be found [here](https://firebase.google.com/docs/projects/api-keys)

## Deployment to Apple App Store

Deploying to the App Store requires gaining access to an Apple Developer Account. Please ensure that this account is somehow tied to the sponsor (Lisa Hsin) or the LECS lab and NOT your personal account, as failure to do so results in the app not being accessible to the sponsor after you leave the project. If the app is deployed with a personal account it may be impossible for future teams to retrieve the deployed app. This is crucial with providing a name for the app once it’s published. A previous team used a personal account to put the app on TestFlight and as a result, the name ‘Wordbuds’ is no longer available for use on our end. An apple developer account should be provided to you if you ask the sponsor. If it is not, reach out to the professor immediately, as the process of obtaining an account can be lengthy. 

Once an apple developer account is created and obtained, you’ll likely begin by placing the app onto TestFlight. [Apple's TestFlight documentation can be found here](https://developer.apple.com/testflight/). This is a fairly simple process, and more in depth instructions can be found in [testflight.md](/docs/deployment-guide/testflight.md) in this folder. 

When preparing the repository and gathering promotional materials, ensure that you keep track of the lowest possible iphone version that's still compatible with the app. As of November 2026, the current lowest version for iphone is 15. Information on the minimum supported type can be found and updated in the [IOS runner file](/baby_words_tracker/ios/Runner.xcodeproj/project.pbxproj)

Once you are through with internal/external testing and want to deploy to the app store, you must submit your app for review. Once it is reviewed and approved, it may take up to a day for it to actually appear on the app store. From there, you're good to go! 

## Android deployment

Android deployment, like Apple deployment, needs a developer account. The link detailing the [setup for a google play console can be found here](https://play.google.com/console/u/0/signup). Please note that this account costs $25, please reach out to the sponsor about possibly having a pre-existing account before paying this. Similar to apple development, please use an account related to the LECS lab or to Lisa Hsin so that future teams are able to continue work on the project.  

When prepping your repository for deployment, ensure that you sign your release as stated by Google Play Store guidelines. Full instructions can be found on [their website](https://developer.android.com/studio/publish/app-signing). 

To create an android app, you need an APK file. This can be created by running `flutter build apk` in the baby_words_tracker file.

Once the repository is versioned and signed, you are able to publish your app and open it up to testers. The Google Play Store has 3 different types of testers, as opposed to Apple's 2. With the Google Play Store, you can utilize both closed, internal, and open testing. Closed testing invites users who may be external to the organization via email, whereas open testing invites anyone external to the organization with a simple url. Internal testing is used for members within the organization, and is what you should use for the development team and the sponsor, whereas closed testing is what you should use for initial testers outside of the LECS lab.

## Cost and Hosting Notes

An apple developer account costs $99 per year. As this app has been hosted on the app store before, the sponsor should be aware of this cost, however it is vitally important to communicate this cost before deploying/re-deploying. Hosting on the Google play store should be free, given that the Google Play Console account is already setup. If the account is not setup, it is a one-time cost of $25.

## Additional Resources

[Android Deployment Documentation](https://developer.android.com/studio/publish/)  
[Apple Deployment Documentation](https://developer.apple.com/)
