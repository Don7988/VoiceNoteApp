//
//  SavedRecordingsView.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//

import SwiftUI

struct SavedRecordingsView: View {
    @Binding var savedDate : Date
    @Binding var leadingSpacing: CGFloat
    var body: some View{
        //Date
        VStack{
            HStack{
                Text("Sep 26, 12:34 PM")
                    .font(.title3)
                Spacer()
            }
            Spacer()
        }
        .padding(.leading, 20)
    }
}

#Preview {
    SavedRecordingsView(savedDate: .constant(Date()), leadingSpacing: .constant(20))
}
