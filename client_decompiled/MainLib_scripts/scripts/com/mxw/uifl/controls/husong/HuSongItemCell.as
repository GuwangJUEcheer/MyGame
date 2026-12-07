package com.mxw.uifl.controls.husong
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.system.ApplicationDomain;
   
   public class HuSongItemCell extends Sprite
   {
      
      private var selectedBg:Sprite;
      
      private var bg:Sprite;
      
      private var titleTxtArr:Array;
      
      private var titleColor:Array;
      
      private var title:MLabel;
      
      private var _selected:Boolean;
      
      private var id:int;
      
      public function HuSongItemCell()
      {
         super();
         this.titleColor = [UIConfig.UI_WHITE,UIConfig.UI_GREEN,UIConfig.UI_BLUE,UIConfig.UI_PINK,UIConfig.UI_ORANGE];
         this.titleTxtArr = LangUtil.get("HUSONG_PINZHI_NAME").split("#");
         var _loc1_:Number = 96 - 2 * UIConfig.BORDER_GAP;
         this.title = BaseUtil.getLabel("");
         addChild(this.title);
         this.title.adjustContent = false;
         this.title.setSize(_loc1_,25);
         this.title.setPosition((96 - _loc1_) / 2,96 + UIConfig.BORDER_GAP);
         this.title.align = "center";
         var _loc2_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_HuSong_IconBg",true);
         if(_loc2_.content)
         {
            this.onLoadComplete(null);
         }
         else
         {
            _loc2_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onLoadComplete);
         }
      }
      
      public function destroy() : void
      {
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function setData(param1:int) : void
      {
         this.id = param1;
         this.title.color = this.titleColor[param1];
         this.title.text = this.titleTxtArr[param1];
         var _loc2_:String = "UISwf_HuSong_Icon" + param1.toString();
         var _loc3_:MovieClip = new UISwfMovieClipAgent(_loc2_,true).mcIgnoreLoading;
         _loc3_.x = _loc3_.y = 3;
         addChildAt(_loc3_,1);
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
         if(this.selectedBg)
         {
            this.selectedBg.visible = param1;
         }
      }
      
      private function onLoadComplete(param1:Event) : void
      {
         if(param1)
         {
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,this.onLoadComplete);
         }
         var _loc2_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_HuSong_IconBg") as Class;
         this.bg = new _loc2_();
         addChildAt(this.bg,0);
         var _loc3_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_HuSong_IconSelected") as Class;
         this.selectedBg = new _loc3_();
         this.selectedBg.x = this.selectedBg.y = -7;
         this.selectedBg.visible = HuSongQuestManager.getInstance().richDegree == this.id ? true : false;
         addChildAt(this.selectedBg,numChildren);
      }
      
      public function get titleTxt() : String
      {
         return this.title.text;
      }
   }
}

