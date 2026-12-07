package com.mxw.uifl.controls.pvp
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class PvpZhanBaoPanel extends Sprite
   {
      
      private var _zhanBaoContainer:Sprite;
      
      private var _background:Sprite;
      
      public function PvpZhanBaoPanel()
      {
         super();
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_PvpUI_PaneSkin",true);
         _loc1_.w = 482;
         _loc1_.h = 140;
         this._background = _loc1_.mcIgnoreLoading;
         addChild(this._background);
         if(_loc1_.content)
         {
            this.createChildren();
         }
         else
         {
            this._background.addEventListener(Event.COMPLETE,this.createChildren);
         }
      }
      
      private function createChildren(param1:Event = null) : void
      {
         if(param1)
         {
            this._background.removeEventListener(Event.COMPLETE,this.createChildren);
         }
         this._zhanBaoContainer = new Sprite();
         this._zhanBaoContainer.x = UIConfig.CONTENT_GAP;
         this._zhanBaoContainer.y = UIConfig.CONTENT_GAP;
         addChild(this._zhanBaoContainer);
      }
      
      public function setData(param1:Array) : void
      {
         var _loc4_:ZhanBaoItem = null;
         if(!this._zhanBaoContainer)
         {
            return;
         }
         BaseUtil.removeAllChild(this._zhanBaoContainer);
         var _loc2_:int = param1 ? int(param1.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new ZhanBaoItem(param1[_loc3_]);
            _loc4_.y = _loc3_ * 23;
            this._zhanBaoContainer.addChild(_loc4_);
            _loc3_++;
         }
      }
   }
}

import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
import com.mxw.data.pk.BattleReportItem;
import com.mxw.uifl.base.controls.MGlowLabel;
import com.mxw.uifl.base.controls.MLabel;
import com.mxw.uifl.controls.pvp.PvpManager;
import flash.display.MovieClip;
import flash.display.Sprite;
import flash.events.TextEvent;
import flash.geom.Point;

class ZhanBaoItem extends Sprite
{
   
   private var _jianIcon:MovieClip;
   
   private var _label:MLabel;
   
   private var _data:BattleReportItem;
   
   public function ZhanBaoItem(param1:BattleReportItem)
   {
      super();
      this._data = param1;
      this.createChildren();
   }
   
   private function createChildren() : void
   {
      this._jianIcon = new UISwfMovieClipAgent("UISwf_PvpUI_JianIcon",true).mcIgnoreLoading;
      this._jianIcon.y = 2;
      addChild(this._jianIcon);
      this._label = new MGlowLabel();
      this._label.mouseChildren = true;
      this._label.setPosition(20,3);
      addChild(this._label);
      this._label.addEventListener(TextEvent.LINK,this.clickLinkHandler);
      this._label.htmlText = PvpManager.getInstance().getZhanBao(this._data);
   }
   
   private function clickLinkHandler(param1:TextEvent) : void
   {
      PvpManager.getInstance().showMenu(this.localToGlobal(new Point(this.mouseX,this.mouseY)),this._data);
   }
}
