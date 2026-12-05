{-# LANGUAGE CApiFFI #-}
{-# LANGUAGE ForeignFunctionInterface #-}

{- |
Module      : Foreign.Lib.SDL.FFI
Copyright   : (c) Nick Breitling 2026
License     : GPL v3 (see LICENSE)
Maintainer  : Nick Breitling <breitling.nw@gmail.com>
Stability   : unstable

SDL functions.
-}
module Foreign.Lib.SDL.FFI where

import Foreign (Ptr, Word8)
import Foreign.C (CBool (..), CFloat, CInt (..), CSize (..))
import Foreign.C.ConstPtr (ConstPtr (..))

import Foreign.Lib.SDL.Types
import Foreign.Util

-- SDL3.Log --------------------------------------------------------------------

-- NOTE Since the above logging take varargs, allowing any format specifiers is
-- a security risk. Instead, the FFI calls each accept 2 strings:
-- 1. The format string, assumed to be PRE-CONFIGURED by the logging library to
--    "%s", or something along those lines
-- 2. The actual message to print

-- The solution kinda sucks, but given a correct logging library, it's safe...

foreign import capi unsafe "SDL3/SDL.h SDL_LogInfo"
  sdlLogInfo :: CInt -> ConstCString -> ConstCString -> IO ()
foreign import capi unsafe "SDL3/SDL.h SDL_LogWarn"
  sdlLogWarn :: CInt -> ConstCString -> ConstCString -> IO ()
foreign import capi unsafe "SDL3/SDL.h SDL_LogError"
  sdlLogError :: CInt -> ConstCString -> ConstCString -> IO ()

-- SDL3.Init -------------------------------------------------------------------

foreign import capi unsafe "SDL3/SDL.h SDL_Init"
  sdlInit :: SDLInitFlags -> IO CBool
foreign import capi unsafe "SDL3/SDL.h SDL_Quit" sdlQuit :: IO ()
foreign import capi unsafe "SDL3/SDL.h SDL_SetAppMetadataProperty"
  sdlSetAppMetadataProperty :: ConstCString -> ConstCString -> IO CBool
foreign import capi unsafe "SDL3/SDL.h SDL_GetAppMetadataProperty"
  sdlGetAppMetadataProperty :: ConstCString -> IO ConstCString

--- SDL3.Video -----------------------------------------------------------------

foreign import capi "SDL3/SDL.h SDL_CreateWindow"
  sdlCreateWindow
    :: ConstCString -> CInt -> CInt -> SDLWindowFlags -> IO (Ptr SDLWindow)
foreign import capi "SDL3/SDL.h SDL_DestroyWindow"
  sdlDestroyWindow :: Ptr SDLWindow -> IO ()

foreign import capi unsafe "SDL3/SDL.h SDL_GetWindowPosition"
  sdlGetWindowPosition :: Ptr SDLWindow -> Ptr CInt -> Ptr CInt -> IO CBool
foreign import capi unsafe "SDL3/SDL.h SDL_GetWindowSize"
  sdlGetWindowSize :: Ptr SDLWindow -> Ptr CInt -> Ptr CInt -> IO CBool

-- TODO setWindowShape and stuff

-- SDL3.Surface ----------------------------------------------------------------

-- XXX no copy is made for the pixel data. Scary!!!
-- foreign import capi unsafe "SDL3/SDL.h SDL_CreateSurfaceFrom"
--   sdlCreateSurfaceFrom
--     :: CInt -> CInt -> SDLPixelFormat -> Ptr () -> CInt -> IO (Ptr SDLSurface)
-- foreign import capi unsafe "SDL3/SDL.h SDL_DestroySurface"
--   sdlDestroySurface :: Ptr SDLSurface -> IO ()

-- SDL3.Render -----------------------------------------------------------------

foreign import capi "SDL3/SDL.h SDL_CreateRenderer" -- XXX Safe due to window system interaction
  sdlCreateRenderer :: Ptr SDLWindow -> ConstCString -> IO (Ptr SDLRenderer)
foreign import capi "SDL3/SDL.h SDL_DestroyRenderer" -- XXX Safe due to potential cleanup
  sdlDestroyRenderer :: Ptr SDLRenderer -> IO ()
foreign import capi unsafe "SDL3/SDL.h SDL_RenderClear"
  sdlRenderClear :: Ptr SDLRenderer -> IO CBool
foreign import capi unsafe "SDL3/SDL.h SDL_RenderPresent"
  sdlRenderPresent :: Ptr SDLRenderer -> IO CBool
foreign import capi unsafe "SDL3/SDL.h SDL_GetTextureSize"
  sdlGetTextureSize :: Ptr SDLTexture -> Ptr CFloat -> Ptr CFloat -> IO CBool
foreign import capi unsafe "SDL3/SDL.h SDL_RenderTexture"
  sdlRenderTexture
    :: Ptr SDLRenderer -> Ptr SDLTexture -> Ptr SDLFRect -> Ptr SDLFRect -> IO CBool
foreign import capi unsafe "SDL3/SDL.h SDL_SetRenderDrawColor"
  sdlSetRenderDrawColor
    :: Ptr SDLRenderer -> Word8 -> Word8 -> Word8 -> Word8 -> IO CBool
foreign import capi unsafe "SDL3/SDL.h SDL_DestroyTexture"
  sdlDestroyTexture :: Ptr SDLTexture -> IO ()
foreign import capi unsafe "SDL3/SDL.h SDL_SetTextureScaleMode"
  sdlSetTextureScaleMode :: Ptr SDLTexture -> SDLScaleMode -> IO CBool
foreign import capi unsafe "SDL3/SDL.h SDL_SetTextureBlendMode"
  sdlSetTextureBlendMode :: Ptr SDLTexture -> SDLBlendMode -> IO CBool

-- SDL3.IOStream ---------------------------------------------------------------

foreign import capi unsafe "SDL3/SDL.h SDL_IOFromMem"
  sdlIOFromMem :: Ptr () -> CSize -> IO (Ptr SDLIOStream)

-- SDL3.Event ------------------------------------------------------------------

foreign import capi unsafe "SDL3/SDL.h SDL_PumpEvents"
  sdlPumpEvents :: IO ()

-- TODO
foreign import capi unsafe "SDL3/SDL.h SDL_PollEvent"
  sdlPollEvent :: Ptr () -> IO CBool

-- SDL3.Mouse ------------------------------------------------------------------

foreign import capi unsafe "SDL3/SDL.h SDL_GetMouseState"
  sdlGetMouseState :: Ptr CFloat -> Ptr CFloat -> IO CInt

foreign import capi unsafe "SDL3/SDL.h SDL_GetGlobalMouseState"
  sdlGetGlobalMouseState :: Ptr CFloat -> Ptr CFloat -> IO CInt
