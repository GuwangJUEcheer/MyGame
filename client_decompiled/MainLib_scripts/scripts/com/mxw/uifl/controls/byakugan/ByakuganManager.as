package com.mxw.uifl.controls.byakugan
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   
   public class ByakuganManager
   {
      
      public var stage:int;
      
      public var count:int;
      
      private var _panel:ByakuganPanel;
      
      public function ByakuganManager()
      {
         super();
      }
      
      public static function getInstance() : ByakuganManager
      {
         return InstanceManager.createSingletonInstance(ByakuganManager);
      }
      
      public function get panel() : ByakuganPanel
      {
         if(this._panel == null)
         {
            this._panel = new ByakuganPanel();
         }
         return this._panel;
      }
      
      public function onStatus(param1:int, param2:int) : void
      {
         this.stage = param1;
         this.count = param2;
         if(this._panel != null)
         {
            this._panel.showStatus(param1,param2);
         }
      }
   }
}

