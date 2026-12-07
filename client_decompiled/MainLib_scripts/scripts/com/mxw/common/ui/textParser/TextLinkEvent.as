package com.mxw.common.ui.textParser
{
   import flash.events.TextEvent;
   
   public class TextLinkEvent extends TextEvent
   {
      
      public static const LINK:String = "mLink";
      
      public function TextLinkEvent(param1:String)
      {
         super(param1);
      }
   }
}

