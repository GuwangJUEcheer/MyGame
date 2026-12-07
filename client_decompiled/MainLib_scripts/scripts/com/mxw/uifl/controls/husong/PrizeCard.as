package com.mxw.uifl.controls.husong
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import gs.TweenLite;
   
   public class PrizeCard extends Sprite
   {
      
      private var cardup:MovieClip;
      
      private var inRotation:Boolean;
      
      private var card:Sprite;
      
      private var carddown:MovieClip;
      
      private var swaped:Boolean;
      
      private var zqValue:MLabel;
      
      private var expValue:MLabel;
      
      public function PrizeCard()
      {
         super();
         this.mouseEnabled = false;
         this.card = new Sprite();
         addChild(this.card);
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_HuSongCard_CardUp") as Class;
         this.cardup = new _loc1_() as MovieClip;
         var _loc2_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_HuSongCard_CardDown") as Class;
         this.carddown = new _loc2_() as MovieClip;
         this.card.addChild(this.carddown);
         this.card.addChild(this.cardup);
         this.zqValue = BaseUtil.getLabel("");
         addChild(this.zqValue);
         this.zqValue.adjustContent = false;
         this.zqValue.setSize(this.cardup.width,20);
         this.zqValue.setPosition(-45,70);
         this.zqValue.color = UIConfig.UI_GREEN;
         this.expValue = BaseUtil.getLabel("");
         addChild(this.expValue);
         this.expValue.adjustContent = false;
         this.expValue.setSize(this.cardup.width,20);
         this.expValue.setPosition(-45,48);
         this.expValue.color = UIConfig.UI_GREEN;
         this.card.addEventListener(MouseEvent.CLICK,this.fanPaiHandler,false,0,true);
         this.card.buttonMode = this.card.useHandCursor = true;
         this.zqValue.mouseEnabled = this.expValue.mouseEnabled = false;
         this.expValue.align = this.zqValue.align = "center";
      }
      
      private function fadeInComplete(param1:Boolean) : void
      {
         this.expValue.visible = this.zqValue.visible = param1;
         this.card.transform.matrix3D = null;
         this.inRotation = false;
      }
      
      private function fanPaiHandler(param1:MouseEvent) : void
      {
         if(this.inRotation)
         {
            return;
         }
         if(this.card.rotationY >= 180)
         {
            this.face = true;
         }
         else
         {
            this.face = false;
         }
      }
      
      public function set face(param1:Boolean) : void
      {
         this.inRotation = true;
         this.swaped = false;
         if(param1)
         {
            TweenLite.to(this.card,1,{
               "rotationY":0,
               "onUpdate":this.updateView,
               "onComplete":this.fadeInComplete,
               "onCompleteParams":[param1]
            });
         }
         else
         {
            TweenLite.to(this.card,1,{
               "rotationY":180,
               "onUpdate":this.updateView,
               "onStart":this.fadeInComplete,
               "onStartParams":[param1]
            });
         }
      }
      
      public function text(param1:String, param2:String) : void
      {
         this.zqValue.text = param1;
         this.expValue.text = param2;
      }
      
      private function updateView() : void
      {
         if(this.swaped == false && this.card.rotationY > 70 && this.card.rotationY < 120)
         {
            this.swaped = true;
            this.card.swapChildren(this.carddown,this.cardup);
         }
      }
      
      public function set click(param1:Boolean) : void
      {
         this.card.mouseChildren = this.card.mouseEnabled = param1;
      }
      
      public function destroy() : void
      {
         this.card.removeEventListener(MouseEvent.CLICK,this.fanPaiHandler);
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
   }
}

