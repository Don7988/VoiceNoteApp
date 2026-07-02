//
//  VoiceNoteView.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//

import SwiftUI

struct VoiceNoteView: View {
    @Binding var appName: String
    @Binding var searchText: String
    var screenSpacing: CGFloat = 20
    var body: some View{
        GeometryReader{ geo in
            
            VStack{
                Spacer()
                    .frame(height: 10)
                HStack{
                    Spacer()
                    Image(systemName:"plus")
                        .padding(.horizontal, 5)
                    Image(systemName:"calendar")
                        .padding(.horizontal, 5)
                    Image(systemName:"square.2.layers.3d.bottom.filled")
                        .padding(.horizontal, 5)
                    Spacer()
                        .frame(width: 20)
                }
                HStack{
                    Text(appName)
                        .padding(.leading, screenSpacing)
                        .font(.system(size: 30, weight: .bold))
                    Spacer()
                }
                ZStack{
                    RoundedRectangle(cornerRadius: 25)
                        .foregroundStyle(.gray)
                        .opacity(0.3)
                        .frame(height: 50)
                        .padding(.horizontal,20)
                    HStack{
                        TextField("", text: $searchText,prompt: Text("Search"))
                            .padding(.leading,35)
                        RoundedRectangle(cornerRadius: 20)
                            .frame(width: 90, height: 35)
                            .padding(.trailing, 30)
                            .foregroundStyle(.white)
                            .shadow(radius: 2)
                            .overlay(content: {
                                HStack{
                                    Spacer()
                                        .frame(width: 5)
                                    Image(.aiLogo)
                                        .resizable()
                                        .frame(width: 20, height: 20)
                                    Text("Ask AI")
                                        .font(.system(size: 12,weight: .bold))
                                        .foregroundStyle(Color.black)
                                    Spacer()
                                }
                                
                            })
                    }
                }
                .padding(.bottom,20)
                SavedRecordingsView(savedDate: .constant(Date()), leadingSpacing: .constant(10))
                Spacer()
                RecordBtnView()
                    .frame(width: geo.size.width/1.5, height: 50)
            }
        }
    }
        
}

#Preview {
    VoiceNoteView(appName: .constant("App Name"), searchText: .constant(""))
}
