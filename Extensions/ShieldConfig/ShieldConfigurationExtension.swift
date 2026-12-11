import ManagedSettings
import ManagedSettingsUI
import TollKit
import UIKit

/// Reads the shared snapshot and draws the shield. This extension does not write the App Group.
final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        make(name: application.localizedDisplayName ?? "This app")
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        make(name: application.localizedDisplayName ?? "This app")
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        make(name: "This site")
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        make(name: "This site")
    }

    private func make(name: String) -> ShieldConfiguration {
        let snapshot = SnapshotStore.load()
        let pages = max(1, snapshot.pagesRequired)
        if TollConfig.handoffMode == .banner && snapshot.shieldPhase == "banner" && snapshot.notificationsAllowed {
            return configuration(
                title: Copy.bannerTitle,
                subtitle: Copy.bannerSubtitle,
                primary: Copy.sendItAgain,
                secondary: Copy.turnBack
            )
        }
        if TollConfig.handoffMode == .banner && !snapshot.notificationsAllowed {
            return configuration(
                title: Copy.shieldTitle(name: name),
                subtitle: Copy.notificationsOffSubtitle,
                primary: Copy.close,
                secondary: nil
            )
        }
        return configuration(
            title: Copy.shieldTitle(name: name),
            subtitle: Copy.shieldSubtitle(pages: pages),
            primary: Copy.payInToll,
            secondary: Copy.turnBack
        )
    }

    private func configuration(title: String, subtitle: String, primary: String, secondary: String?) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: nil,
            backgroundColor: TicketImage.ground,
            icon: TicketImage.make(),
            title: ShieldConfiguration.Label(text: title, color: TicketImage.text),
            subtitle: ShieldConfiguration.Label(text: subtitle, color: TicketImage.muted),
            primaryButtonLabel: ShieldConfiguration.Label(text: primary, color: TicketImage.ground),
            primaryButtonBackgroundColor: TicketImage.text,
            secondaryButtonLabel: secondary.map { ShieldConfiguration.Label(text: $0, color: TicketImage.text) }
        )
    }
}
