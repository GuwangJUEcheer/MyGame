package com.mxw.uifl.controls.spousal
{
   import com.mxw.common.API;
   import com.mxw.common.tools.Earthquake;
   import com.mxw.skills.effects.EffectHandler;
   import com.mxw.skills.effects.FlowersEffect;
   
   public class WeddingWindowController
   {
      
      private static var weddingController:WeddingWindowController;
      
      private var charData:Object;
      
      public var isWedding:Boolean;
      
      public function WeddingWindowController()
      {
         super();
      }
      
      public static function getInstance() : WeddingWindowController
      {
         if(weddingController == null)
         {
            weddingController = new WeddingWindowController();
         }
         return weddingController;
      }
      
      public function get Data() : Object
      {
         return this.charData;
      }
      
      public function weddingEffect() : void
      {
         Earthquake.go(API.map,10,5);
         var _loc1_:FlowersEffect = new FlowersEffect();
         EffectHandler.getInstance().add(_loc1_);
      }
      
      public function set Data(param1:Object) : void
      {
         this.charData = param1;
      }
      
      public function setData(param1:Object) : void
      {
         this.isWedding = true;
         this.charData = param1;
         API.ui.content.showWeddingWindow();
         this.weddingEffect();
         if(Boolean(API.ui.content.troopWindow) && Boolean(API.ui.content.troopWindow.consortPane))
         {
            API.client.Friend_requestTaInfo();
         }
      }
   }
}

