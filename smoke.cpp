#include <imgui.h>
#include <backends/imgui_impl_sdl3.h>
#include <backends/imgui_impl_sdlgpu3.h>
#define SDL_MAIN_HANDLED
#include <SDL3/SDL.h>
#include <SDL3/SDL_main.h>
#include <cstdio>

int main()
{
    if (!IMGUI_CHECKVERSION() || SDL_GetVersion() != SDL_VERSION)
        return 1;
    SDL_SetMainReady();
    SDL_SetHint(SDL_HINT_VIDEO_DRIVER, "dummy");
    if (!SDL_Init(SDL_INIT_VIDEO))
    {
        std::fprintf(stderr, "SDL_Init failed: %s\n", SDL_GetError());
        return 2;
    }
    SDL_Window* window = SDL_CreateWindow("smoke", 1024, 768, SDL_WINDOW_HIDDEN);
    if (!window)
    {
        std::fprintf(stderr, "SDL_CreateWindow failed: %s\n", SDL_GetError());
        return 3;
    }

    ImGui::CreateContext();
    ImGuiIO& io = ImGui::GetIO();
    io.IniFilename = nullptr;
    if (!ImGui_ImplSDL3_InitForSDLGPU(window))
        return 4;
    // Exercise the GPU backend without requiring a GPU on CI runners.
    if (ImGui_ImplSDLGPU3_GetRenderState() != nullptr)
        return 5;
    io.BackendFlags |= ImGuiBackendFlags_RendererHasTextures;
    ImGui_ImplSDL3_NewFrame();
    ImGui::NewFrame();
    ImGui::ShowDemoWindow();
    ImGui::Render();
    const bool drew = ImGui::GetDrawData()->TotalVtxCount > 0;
    ImGui_ImplSDL3_Shutdown();
    ImGui::DestroyContext();
    SDL_DestroyWindow(window);
    SDL_Quit();
    return drew ? 0 : 6;
}
