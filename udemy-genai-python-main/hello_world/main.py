from dotenv import load_dotenv
from openai import OpenAI

load_dotenv()

client = OpenAI(
    OPENAI_API_KEY=sk-proj-SKG-CgdCyllvx6EPHIpcZLS1pd-XGnQ-MeMedNHB0Fy2Zbtaj9Am6oKGmWSm88ngiEPbdi6nkGbPnyT3BlbkFJt-tNNIiL2iwPoJFYcHyB3xPdDp1ZK3NrPKjRRGACOmda9VeuJEXUeD7dGx3LNWvSVHdiK32lMA
)

response = client.chat.completions.create(
    model="gpt-4o-mini",
    messages=[
        { "role": "user", "content": "Hey, I am Santosh Kumar! Nice to meet you"}
    ]
)

print(response.choices[0].message.content)