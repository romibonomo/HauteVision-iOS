import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    
    var body: some View {
        TabView {
            // Home Tab
            MyHealthView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            // Profile Tab
            ProfileView()
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
        }
        .tint(.blue)
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
            .environmentObject(AuthViewModel())
    }
}

