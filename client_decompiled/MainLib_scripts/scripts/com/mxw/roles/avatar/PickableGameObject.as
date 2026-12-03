package com.mxw.roles.avatar
{
   import com.mxw.common.API;
   import flash.events.Event;
   
   public class PickableGameObject extends InteractiveAnimation
   {
      
      public function PickableGameObject()
      {
         super();
      }
      
      public function onPick() : void
      {
      }
      
      override protected function onMouseSelect(param1:Event) : void
      {
         if(this.pickable)
         {
            API.world.bgFlagHandler.startToPick(this);
         }
         else
         {
            API.ui.addNotice(this.noPickWarning);
         }
      }
      
      public function get duration() : int
      {
         return 5000;
      }
      
      public function get pickDesc() : String
      {
         return "";
      }
      
      public function get noPickWarning() : String
      {
         return "";
      }
      
      public function get pickable() : Boolean
      {
         return true;
      }
   }
}

