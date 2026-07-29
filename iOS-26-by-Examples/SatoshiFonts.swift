import CoreText
import Foundation

enum SatoshiFonts {
    private static let filenames = [
        "Satoshi-Regular",
        "Satoshi-Medium",
        "Satoshi-Bold",
    ]

    static func register() {
        for filename in filenames {
            guard let url = Bundle.main.url(
                forResource: filename,
                withExtension: "otf"
            ) else {
                assertionFailure("Missing bundled font: \(filename).otf")
                continue
            }

            var registrationError: Unmanaged<CFError>?
            if !CTFontManagerRegisterFontsForURL(
                url as CFURL,
                .process,
                &registrationError
            ) {
                let error = registrationError?.takeRetainedValue()
                let code = error.map { CFErrorGetCode($0) }
                if code != CTFontManagerError.alreadyRegistered.rawValue {
                    assertionFailure(
                        "Could not register \(filename): \(String(describing: error))"
                    )
                }
            }
        }
    }
}
