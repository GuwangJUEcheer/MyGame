package com.mxw.uifl.controls
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.events.ChatEvent;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class FaceWindow2 extends MWindow
   {
      
      private var _bg:DisplayObject;
      
      private var _disPatch:Boolean = true;
      
      public function FaceWindow2()
      {
         super();
         this.createChildren();
         addEventListener(MouseEvent.ROLL_OUT,this.onFacePaneRollOut);
      }
      
      private function loadCompeleteHandler(param1:Event) : void
      {
         ProgressView.hideProgress(this);
      }
      
      public function setDisptch(param1:Boolean) : void
      {
         this._disPatch = param1;
      }
      
      private function createFaces() : void
      {
         var _loc4_:Number = NaN;
         var _loc5_:int = 0;
         var _loc6_:UISwfMovieClipAgent = null;
         var _loc1_:String = "UISwf_faces_face";
         var _loc2_:UISwfMovieClipAgent = new UISwfMovieClipAgent(_loc1_ + "1",true);
         if(!_loc2_.content)
         {
            ProgressView.showProgress(this,0);
            _loc2_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.loadCompeleteHandler);
         }
         var _loc3_:Number = 8;
         _loc4_ = 8;
         _loc5_ = 1;
         while(_loc5_ < 37)
         {
            _loc6_ = new UISwfMovieClipAgent(_loc1_ + _loc5_,true);
            _loc6_.mcIgnoreLoading.x = _loc3_;
            _loc6_.mcIgnoreLoading.y = _loc4_;
            _loc6_.mcIgnoreLoading.name = "f" + _loc5_;
            addChild(_loc6_.mcIgnoreLoading);
            _loc6_.mcIgnoreLoading.buttonMode = _loc6_.mcIgnoreLoading.useHandCursor = true;
            _loc6_.mcIgnoreLoading.addEventListener(MouseEvent.CLICK,this.onFaceClick);
            if(_loc5_ % 6 == 0)
            {
               _loc4_ += 29;
               _loc3_ = 8;
            }
            else
            {
               _loc3_ += 29;
            }
            _loc5_++;
         }
      }
      
      private function createChildren() : void
      {
         this._bg = new FacePane_background();
         this._bg.width = 188;
         this._bg.height = 188;
         addChild(this._bg);
         this.createFaces();
      }
      
      private function onFaceClick(param1:MouseEvent) : void
      {
         var _loc2_:ChatEvent = new ChatEvent(ChatEvent.UI_INSERT_FACE,true);
         _loc2_.faceId = param1.currentTarget.name;
         if(this._disPatch)
         {
            ChatEvent.dispatcher.dispatchEvent(_loc2_);
         }
         else
         {
            this.dispatchEvent(_loc2_);
         }
         this.onFacePaneRollOut(param1);
      }
      
      private function onFacePaneRollOut(param1:MouseEvent) : void
      {
         onCloseBtnClick(param1);
      }
   }
}

