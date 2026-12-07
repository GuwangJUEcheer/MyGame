package com.mxw.common.mp3
{
   import flash.events.IEventDispatcher;
   
   public interface IAudioPlayer extends IEventDispatcher
   {
      
      function get loadedPercent() : Number;
      
      function set playPosition(param1:uint) : void;
      
      function stop() : void;
      
      function load(param1:String, param2:Number = 1000, param3:Boolean = false) : void;
      
      function get url() : String;
      
      function get totalTime() : uint;
      
      function get status() : uint;
      
      function set volume(param1:Number) : void;
      
      function pause() : void;
      
      function get volume() : Number;
      
      function play() : void;
      
      function get playPosition() : uint;
   }
}

