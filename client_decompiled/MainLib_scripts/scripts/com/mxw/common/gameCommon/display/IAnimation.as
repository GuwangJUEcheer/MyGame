package com.mxw.common.gameCommon.display
{
   public interface IAnimation extends ITick
   {
      
      function nextFrame() : void;
      
      function stop() : void;
      
      function get delay() : int;
      
      function gotoAndPlay(param1:int) : void;
      
      function prevFrame() : void;
      
      function get totalFrames() : int;
      
      function get frame() : int;
      
      function play() : void;
      
      function get action() : int;
      
      function addFrameScript(... rest) : void;
      
      function setAction(param1:int, param2:Boolean = true, param3:Boolean = false) : void;
      
      function set frame(param1:int) : void;
      
      function get allActions() : Array;
      
      function gotoAndStop(param1:int) : void;
      
      function set direction(param1:int) : void;
      
      function get direction() : int;
   }
}

