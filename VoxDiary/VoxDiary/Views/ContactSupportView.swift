import SwiftUI

struct ContactSupportView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTopic = "General"
    @State private var name = ""
    @State private var email = ""
    @State private var message = ""
    @State private var isSubmitting = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isSuccess = false

    private let topics = [
        "General",
        "Bug Report",
        "Feature Request",
        "Subscription Issue",
        "Transcription Quality",
        "Data & Privacy",
        "Other"
    ]

    var body: some View {
        NavigationStack {
            Form {
                topicSection
                contactInfoSection
                messageSection
                submitSection
            }
            .navigationTitle("Contact Support")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert(isSuccess ? "Message Sent" : "Error",
                   isPresented: $showAlert) {
                Button("OK") {
                    if isSuccess { dismiss() }
                }
            } message: {
                Text(alertMessage)
            }
        }
    }

    private var topicSection: some View {
        Section {
            Picker("Topic", selection: $selectedTopic) {
                ForEach(topics, id: \.self) { topic in
                    Text(topic).tag(topic)
                }
            }
        } header: {
            Text("What's this about?")
        }
    }

    private var contactInfoSection: some View {
        Section {
            TextField("Name (optional)", text: $name)
            TextField("Email", text: $email)
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .autocorrectionDisabled()
        } header: {
            Text("Your Info")
        }
    }

    private var messageSection: some View {
        Section {
            TextEditor(text: $message)
                .frame(minHeight: 120)
                .overlay(alignment: .topLeading) {
                    if message.isEmpty {
                        Text("Describe your issue or feedback...")
                            .foregroundStyle(.tertiary)
                            .padding(.top, 8)
                            .padding(.leading, 4)
                            .allowsHitTesting(false)
                    }
                }
        } header: {
            Text("Message")
        }
    }

    private var submitSection: some View {
        Section {
            Button {
                submitFeedback()
            } label: {
                HStack {
                    Spacer()
                    if isSubmitting {
                        ProgressView()
                            .controlSize(.regular)
                    } else {
                        Text("Send Message")
                            .font(.headline)
                    }
                    Spacer()
                }
            }
            .disabled(!isFormValid || isSubmitting)
            .listRowBackground(
                isFormValid && !isSubmitting
                    ? Color(hex: "6C5CE7")
                    : Color.gray.opacity(0.3)
            )
            .foregroundStyle(.white)
        }
    }

    private var isFormValid: Bool {
        !email.trimmingCharacters(in: .whitespaces).isEmpty
            && email.contains("@")
            && !message.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func submitFeedback() {
        isSubmitting = true

        let feedback = FeedbackRequest(
            topic: selectedTopic,
            name: name.isEmpty ? nil : name,
            email: email.trimmingCharacters(in: .whitespaces),
            message: message.trimmingCharacters(in: .whitespaces)
        )

        Task {
            do {
                let backendURL = ProcessInfo.processInfo.environment["FEEDBACK_BACKEND_URL"]
                    ?? "https://formspree.io/f/placeholder"

                guard let url = URL(string: backendURL) else {
                    await MainActor.run {
                        isSubmitting = false
                        openMailtoFallback(feedback)
                    }
                    return
                }

                var request = URLRequest(url: url)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.timeoutInterval = 10
                request.httpBody = try JSONEncoder().encode(feedback)

                let (_, response) = try await URLSession.shared.data(for: request)

                await MainActor.run {
                    isSubmitting = false
                    if let httpResponse = response as? HTTPURLResponse,
                       (200...299).contains(httpResponse.statusCode) {
                        alertMessage = "Thank you for reaching out! We'll get back to you within 24 hours."
                        isSuccess = true
                    } else {
                        openMailtoFallback(feedback)
                    }
                    showAlert = true
                }
            } catch {
                await MainActor.run {
                    isSubmitting = false
                    openMailtoFallback(feedback)
                    showAlert = true
                }
            }
        }
    }

    private func openMailtoFallback(_ feedback: FeedbackRequest) {
        let subject = "[VoxDiary] \(feedback.topic ?? "Support")"
        let body = """
        Name: \(feedback.name ?? "Not provided")
        Email: \(feedback.email)
        Topic: \(feedback.topic ?? "General")

        Message:
        \(feedback.message)
        """
        let encodedSubject = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let encodedBody = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

        if let mailtoURL = URL(string: "mailto:support@zzoutuo.com?subject=\(encodedSubject)&body=\(encodedBody)") {
            if UIApplication.shared.canOpenURL(mailtoURL) {
                UIApplication.shared.open(mailtoURL)
                alertMessage = "Your email app has been opened. Please send the pre-filled email to reach our support team."
                isSuccess = true
            } else {
                alertMessage = "Unable to open email. Please email us directly at support@zzoutuo.com with your message."
                isSuccess = false
            }
        } else {
            alertMessage = "Please email us directly at support@zzoutuo.com with your message."
            isSuccess = false
        }
    }
}

struct FeedbackRequest: Codable {
    let topic: String?
    let name: String?
    let email: String
    let message: String
}

#Preview {
    ContactSupportView()
}
