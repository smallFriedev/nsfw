---
version: "0.1.2"
level: copilot
processes:
  design: pair
  implementation: assist
  testing: none
  documentation: assist
  review: copilot
  deployment: none
components:
  Source/nsfw/init.luau: none
  Source/nsfw/Types.luau: none
  Source/nsfw/Domains/Global.luau: assist
  Source/nsfw/Domains/Public.luau: assist
  Source/nsfw/Domains/Private.luau: assist
  Source/nsfw/Domains/Events/: assist
  Source/nsfw/Domains/Internals/Networking.luau: assist
  Source/nsfw/Domains/Internals/Snitch.luau: pair
  Source/nsfw/Domains/Internals/Utils/DeepFreeze.luau: assist
  README.md: assist
---

This format is based on [AI-DECLARATION.md](https://ai-declaration.md/en/0.1.2/).

## Notes

> For this Markdown file, I had the same LLM read this and all my sessions to make sure things are as accurate as can be.
 
The LLMs used were Gemini 4 Neon/Hydrogen.

They were mostly used to review the code, repeatedly across five sessions I missed something and the LLM would tell me what broke because after one thing I would start on the next without testing if everything was still fine.

It also did a lot for the design, I wanted to have a second opinion on the design decisions I was making and make sure it wasn't shit but it also proposed decisions that I adopted like splitting `Private/Public` from `Global`, placing the unreliable options into `Events.U` rather on `Events` itself, deep freezing tables written, and the naming of the Domains (originally from single letters: `G_` & `P_`).

For documentation it caught a few mistakes I had on the `README` file, coached me on good commenting practices, and also fact checked this file.

On implementation, almost all of that was from `Snitch` because I had it write the type functions though I'm planning on redoing that implementation once I have `nsfw.Client/Server` implemented to pass the `Player` to the Server.
