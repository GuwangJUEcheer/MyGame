package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.data.mai.MaiStatistic;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class JingMaiMap extends Sprite
   {
      
      private var _maiData:MaiStatistic;
      
      private var _bg:DisplayObject;
      
      private var _maiButtons:Array = [];
      
      private var _ponitsView:MovieClip;
      
      private var _currentMai:PointButton;
      
      public function JingMaiMap()
      {
         super();
         this.init();
      }
      
      public function setMai(param1:int) : void
      {
         if(this._currentMai)
         {
            this._currentMai.isLight = false;
         }
         if(param1 >= 0 && param1 < this._maiButtons.length)
         {
            this._currentMai = this._maiButtons[param1] as PointButton;
            this._currentMai.isLight = true;
         }
      }
      
      private function clickPointHandler(param1:MouseEvent) : void
      {
         if(this._currentMai != param1.currentTarget)
         {
            if(this._currentMai)
            {
               this._currentMai.isLight = false;
            }
            this._currentMai = param1.currentTarget as PointButton;
            this._currentMai.isLight = true;
            if(parent)
            {
               JingMaiPanel(parent).tabBar.selectedIndex = this._currentMai.index;
            }
         }
      }
      
      private function init() : void
      {
         var _loc3_:DisplayObject = null;
         this._bg = new UISwfMovieClipAgent("UISwf_JingMai_MapSKin",true).mcIgnoreLoading;
         addChild(this._bg);
         this._ponitsView = new JingMaiMapF();
         this._ponitsView.x = 46;
         this._ponitsView.y = 47;
         addChild(this._ponitsView);
         var _loc1_:int = this._ponitsView.numChildren;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._ponitsView.getChildAt(_loc2_);
            if(_loc3_ is PointButton)
            {
               this._maiButtons.push(_loc3_);
               PointButton(_loc3_).index = this._maiButtons.length;
               PointButton(_loc3_).addEventListener(MouseEvent.CLICK,this.clickPointHandler,false,0,true);
            }
            _loc2_++;
         }
      }
      
      public function updatePointTip(param1:MaiStatistic) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:PointButton = null;
         var _loc5_:Object = null;
         var _loc6_:String = null;
         if(!param1)
         {
            return;
         }
         if(!this._maiData || this._maiData.listId != param1.listId)
         {
            this._maiData = param1;
            _loc2_ = int(this._maiButtons.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = this._maiButtons[_loc3_];
               _loc5_ = JingMaiSource.getInstance().getMaiSource(_loc3_,param1);
               _loc6_ = "<font color=\'#ffffff\'>" + _loc5_.name + "：<br/>" + _loc5_.desc + "</font>";
               MToolTipText.createToolTip(PopUpMananger.stage,_loc4_,_loc6_);
               _loc3_++;
            }
         }
      }
   }
}

