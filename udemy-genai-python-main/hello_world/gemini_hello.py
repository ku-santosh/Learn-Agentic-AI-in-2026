from google import genai

client = genai.Client(
    api_key=""
)

interaction = client.interactions.create(
    model="gemini-3.5-flash",
    input="Explain how AI works in a few words"

)
for event in interaction:
    print(event)
    print("-----")
print(interaction.output_text)