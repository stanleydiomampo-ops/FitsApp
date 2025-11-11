//
//  GoalView.swift
//  Survey
//
//  Created by Stanley Diomampo on 7/11/2025.
//

import SwiftUI
import Combine

// Shared data model to store user's goal settings
class GoalSettings: ObservableObject {
    @Published var activityLevel: String = ""
    @Published var treeName: String = ""
    @Published var isGoalSet: Bool = false
}

//Hex Code Converter
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

//Flipped Button
struct FlippableButton: View {
    let activity: String
    let selectedActivity: String?
    let isFlipped: Bool
    let onSelect: () -> Void
    let onTap: () -> Void
    let onLongPress: () -> Void
    
    var body: some View {
        let isSelected = selectedActivity == activity
        
        ZStack {
            // Front side (image) - shown when NOT selected
            Image(activity.capitalized)
                .resizable()
                .scaledToFit()
                .frame(width: 95, height: 95)
                .opacity(isSelected ? 0 : 1)
                .rotation3DEffect(
                    .degrees(isSelected ? 180 : 0),
                    axis: (x: 0, y: 1, z: 0)
                )
            
            // Back side (step goals) - shown when selected
            VStack(spacing: 4) {
                Text(activity.capitalized)
                    .font(.custom("Poppins-Bold", size: 14))
                    .foregroundStyle(.white)
                
                Text(infoText(for: activity))
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
            }
            .frame(width: 95, height: 95)
            .background(Color(hex: "#7574A7"))
            .cornerRadius(15)
            .opacity(isSelected ? 1 : 0)
            .rotation3DEffect(
                .degrees(isSelected ? 0 : -180),
                axis: (x: 0, y: 1, z: 0)
            )
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isSelected)
        .onTapGesture {
            onTap()
        }
    }
    
    // Description
    func infoText(for activity: String) -> String {
        switch activity {
        case "casual": return "35,000 \n Steps"
        case "committed": return "52,500 \n Steps"
        case "consistent": return "70,000 \n Steps"
        default: return ""
        }
    }
}

struct GoalView: View {
    var onDismiss: () -> Void
    
    @StateObject private var goalSettings = GoalSettings()
    @State private var selectedActivity: String? = nil
    @State private var treeName: String = ""
    @State private var showingCustomisation: Bool = false
    @State private var showConfirmation: Bool = false
    @State private var isDismissing: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // The Heading - Original design
                ZStack {
                    Image("Ellipse 3")
                        .offset(x: 100, y: -82)
                    Image("Ellipse 2")
                        .offset(x: -60, y: -89)
                    Image("Ellipse 1")
                        .offset(x: -140, y: -105)
                    
                    Text("Plan Your")
                        .font(.custom("Poppins-Regular", size: 26))
                        .foregroundStyle(.white)
                        .offset(x: -105, y: -110)
                    Text("Weekly")
                        .font(.custom("Poppins-SemiBold", size: 32))
                        .foregroundStyle(.white)
                        .offset(x: -106, y: -75)
                    Text("Goal")
                        .font(.custom("Poppins-Bold", size: 32))
                        .foregroundStyle(.white)
                        .offset(x: -4, y: -75)
                }
                .frame(height: 300)
                .frame(maxWidth: .infinity)
                .clipShape(
                    RoundedRectangle(cornerRadius: 30)
                        .offset(y: -160)
                )
                .padding(.bottom, -150)
                
                VStack(spacing: 32) {
                    // Question 1 - Card with improved layout
                        VStack(spacing: 20) {
                            Text("How active do you want to be?")
                                .font(.custom("Poppins-Bold", size: 20))
                                .foregroundStyle(Color(hex: "#595880"))
                                .multilineTextAlignment(.center)
                            
                            HStack(spacing: 15) {
                                FlippableButton(
                                    activity: "casual",
                                    selectedActivity: selectedActivity,
                                    isFlipped: false,
                                    onSelect: { selectedActivity = "casual" },
                                    onTap: {
                                        // Haptic feedback
                                        let impact = UIImpactFeedbackGenerator(style: .light)
                                        impact.impactOccurred()
                                        
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            // Toggle selection
                                            if selectedActivity == "casual" {
                                                selectedActivity = nil
                                                goalSettings.activityLevel = "" // Clear when deselected
                                            } else {
                                                selectedActivity = "casual"
                                                goalSettings.activityLevel = "casual" // Save to goalSettings
                                            }
                                        }
                                    },
                                    onLongPress: {}
                                )
                                
                                FlippableButton(
                                    activity: "committed",
                                    selectedActivity: selectedActivity,
                                    isFlipped: false,
                                    onSelect: { selectedActivity = "committed" },
                                    onTap: {
                                        let impact = UIImpactFeedbackGenerator(style: .light)
                                        impact.impactOccurred()
                                        
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            // Toggle selection
                                            if selectedActivity == "committed" {
                                                selectedActivity = nil
                                                goalSettings.activityLevel = "" // Clear when deselected
                                            } else {
                                                selectedActivity = "committed"
                                                goalSettings.activityLevel = "committed" // Save to goalSettings
                                            }
                                        }
                                    },
                                    onLongPress: {}
                                )
                                
                                FlippableButton(
                                    activity: "consistent",
                                    selectedActivity: selectedActivity,
                                    isFlipped: false,
                                    onSelect: { selectedActivity = "consistent" },
                                    onTap: {
                                        let impact = UIImpactFeedbackGenerator(style: .light)
                                        impact.impactOccurred()
                                        
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            // Toggle selection
                                            if selectedActivity == "consistent" {
                                                selectedActivity = nil
                                                goalSettings.activityLevel = "" // Clear when deselected
                                            } else {
                                                selectedActivity = "consistent"
                                                goalSettings.activityLevel = "consistent" // Save to goalSettings
                                            }
                                        }
                                    },
                                    onLongPress: {}
                                )
                            }
                            
                            HStack(spacing: 4) {
                                Image(systemName: "hand.tap.fill")
                                    .font(.system(size: 11))
                                Text("Tap to select and see your weekly step goal")
                                    .font(.custom("Poppins-Regular", size: 12))
                            }
                            .foregroundStyle(Color(hex: "#595880").opacity(0.6))
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity)
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.08), radius: 20, x: 0, y: 8)
                        .padding(.horizontal, 20)
                        
                        // Question 2 - Card with improved layout
                        VStack(spacing: 20) {
                            Text("What do you want your tree to be named?")
                                .font(.custom("Poppins-Bold", size: 20))
                                .foregroundStyle(Color(hex: "#595880"))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                            
                            TextField("Enter tree name", text: $treeName)
                                .font(.custom("Poppins-Regular", size: 16))
                                .padding(16)
                                .background(Color(hex: "#F5F5F8"))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            treeName.isEmpty ? Color(hex: "#7574A7").opacity(0.3) : Color(hex: "#7574A7"),
                                            lineWidth: 2
                                        )
                                )
                                .submitLabel(.done)
                            
                            // Confirm Button
                            Button(action: {
                                // Haptic feedback
                                let impact = UIImpactFeedbackGenerator(style: .medium)
                                impact.impactOccurred()
                                
                                // Save the tree name
                                goalSettings.treeName = treeName
                                showConfirmation = true
                                
                                // Hide confirmation and reset text after 2 seconds
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    withAnimation {
                                        showConfirmation = false
                                        treeName = "" // Reset the text field
                                    }
                                }
                            }) {
                                HStack {
                                    Image(systemName: showConfirmation ? "checkmark.circle.fill" : "checkmark.circle")
                                        .font(.system(size: 16, weight: .semibold))
                                    Text(showConfirmation ? "Confirmed!" : "Confirm")
                                        .font(.custom("Poppins-SemiBold", size: 16))
                                }
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    !treeName.trimmingCharacters(in: .whitespaces).isEmpty
                                        ? Color(hex: "#7574A7")
                                        : Color(hex: "#7574A7").opacity(0.5)
                                )
                                .cornerRadius(12)
                            }
                            .disabled(treeName.trimmingCharacters(in: .whitespaces).isEmpty)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showConfirmation)
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity)
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.08), radius: 20, x: 0, y: 8)
                        .padding(.horizontal, 20)
                    
                    Spacer(minLength: 40)
                }
                .padding(.top, 28)
            }
        }
        .background(Color(hex: "#F5F5F8").ignoresSafeArea())
        .overlay(alignment: .bottom) {
            // White rounded rectangle at the bottom
            RoundedRectangle(cornerRadius: 30)
                .fill(Color.white)
                .frame(height: 80)
                .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: -5)
                .offset(y: 30)
                .ignoresSafeArea(edges: .bottom)
                .opacity(isDismissing ? 0 : 1)
                .animation(.easeOut(duration: 0.15), value: isDismissing)
        }
        .overlay(alignment: .bottom) {
            // Down button -> navigate back to TreeView
            Button {
                isDismissing = true
                withAnimation(.spring(response: 0.45, dampingFraction: 0.9)) {
                    onDismiss()
                }
            } label: {
                Image(systemName:"arrow.down")
                    .font(Font.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .opacity(0.8)
            }
            .buttonStyle(GlassButtonStyle())
            .padding(.bottom, -22)
            .opacity(isDismissing ? 0 : 1)
            .animation(.easeOut(duration: 0.15), value: isDismissing)
        }
        .compositingGroup()
    }
}

#Preview {
    GoalView(onDismiss: {})
}
