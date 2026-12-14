//
//  HomeView.swift
//  TapFrenzy
//
//  Created by COBSCCOMP252P-010 on 2026-11-29.
//


import SwiftUI

struct HomeView: View {
    private let arcadeFont = "PressStart2P-Regular"

    var body: some View {
        NavigationStack {
            ZStack {
                Image("ArcadeBackground")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                Color.black.opacity(0.55)
                    .ignoresSafeArea()

                VStack(spacing: 35) {
                    Spacer()

                    VStack(spacing: 18) {
                        Text("ARCADE")
                            .font(.custom(arcadeFont, size: 34))
                            .foregroundColor(.yellow)

                        Text("GAME CENTER")
                            .font(.custom(arcadeFont, size: 12))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    VStack(spacing: 22) {
                        NavigationLink(destination: ContentView()) {
                            gameButton(
                                title: "TAP FRENZY",
                                subtitle: "Test your speed!"
                            )
                        }

                        NavigationLink(destination: LightItUp()) {
                            gameButton(
                                title: "LIGHT IT UP",
                                subtitle: "Find the glowing tile!"
                            )
                        }
                        NavigationLink(destination: QuizRush()) {
                            gameButton(
                                title: "Quiz Rush",
                                subtitle: "Test your gk!"
                            )
                        }
                    }
                    .padding(.horizontal, 25)

                    Spacer()

                    Text("SELECT YOUR GAME")
                        .font(.custom(arcadeFont, size: 9))
                        .foregroundColor(.white.opacity(0.7))

                    Spacer()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(.yellow)
    }

    private func gameButton(title: String, subtitle: String) -> some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.custom(arcadeFont, size: 13))
                .foregroundColor(.black)

            Text(subtitle)
                .font(.custom(arcadeFont, size: 8))
                .foregroundColor(.black.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 25)
        .background(Color.yellow)
        .overlay {
            Rectangle()
                .stroke(Color.white, lineWidth: 4)
        }
        //.shadow(color: .black.opacity(0.5), radius: 0, x: 6, y: 6)
    }
}
