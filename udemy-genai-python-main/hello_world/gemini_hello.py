from google import genai

client = genai.Client(
    api_key="AQ.-SKG-Ab8RN6KMjxY_Ok4IMgb4qUHXhLdMcHTBiSnZFF-xyuqjdhduEg"
)

interaction = client.interactions.create(
    model="gemini-3.5-flash",
    input="Explain how AI works in a few words"

)
for event in interaction:
    print(event)
    print("-----")
print(interaction.output_text)