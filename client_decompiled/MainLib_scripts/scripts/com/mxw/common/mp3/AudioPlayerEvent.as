package com.mxw.common.mp3
{
   import flash.events.Event;
   
   public class AudioPlayerEvent extends Event
   {
      
      public static const STATUS_CHANGE:String = "statusChange";
      
      public static const LOAD_PROGRESS:String = "loadProgress";
      
      public static const LOAD_COMPLETE:String = "loadComplete";
      
      public static const LOAD_ERROR:String = "loadError";
      
      public static const BUFFER_TIMEOUT:String = "bufferTimeout";
      
      public static const PLAY_COMPLETE:String = "playComplete";
      
      public static const PLAY_POSITION_SET:String = "playPositionSet";
      
      public static const VOLUME_CHANGE:String = "volumeChange";
      
      public function AudioPlayerEvent(param1:String, param2:Boolean = true, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
      
      override public function clone() : Event
      {
         return new AudioPlayerEvent(type,bubbles,cancelable);
      }
   }
}

