import asyncio

from app.seed.runner import run_seed

if __name__ == "__main__":
    asyncio.run(run_seed())
