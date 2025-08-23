import SwiftUI

struct ExperimentalPage: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Experimental Features")
                .font(.largeTitle)
                .bold()
            
            Text("This page is for testing upcoming UI ideas and prototypes.")
                .multilineTextAlignment(.center)
                .padding()
            
            Spacer()
        }
        .padding()
    }
}
