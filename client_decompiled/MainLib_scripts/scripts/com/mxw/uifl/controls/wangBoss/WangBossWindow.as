package com.mxw.uifl.controls.wangBoss
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.data.wang.WangInfo;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.PageComponent;
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class WangBossWindow extends MWindow
   {
      
      private var background2:Sprite;
      
      private var data:Array;
      
      private var cell0:WangBossCell;
      
      private var _pageComponent:PageComponent;
      
      private var cell2:WangBossCell;
      
      private var cells:Array;
      
      private var cell1:WangBossCell;
      
      public function WangBossWindow()
      {
         super();
         this.data = [];
         this.createUI();
         this.setBaseData();
         title = CN.WANG_BOSS_TITLE;
      }
      
      public function setData(param1:Array) : void
      {
         var _loc4_:WangInfo = null;
         this.removeData();
         param1.sortOn("index",Array.NUMERIC);
         var _loc2_:int = int(param1.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1[_loc3_];
            if(_loc3_ == _loc4_.index && Boolean(this.data[_loc3_]))
            {
               this.data[_loc3_].alive = _loc4_.alive;
               this.data[_loc3_].nextTime = _loc4_.nextTime;
            }
            _loc3_++;
         }
         if(this._pageComponent)
         {
            removeChild(this._pageComponent);
            this._pageComponent = null;
         }
         this._pageComponent = new PageComponent(_loc2_,3);
         this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.__setPage,false,0,true);
         this._pageComponent.x = background.width - this._pageComponent.width >> 1;
         this._pageComponent.y = this.background2.y + this.background2.height;
         addChild(this._pageComponent);
         this.requestData();
      }
      
      private function removeData() : void
      {
         var _loc1_:int = int(this.cells.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this.cells[_loc2_].removeData();
            _loc2_++;
         }
      }
      
      private function createUI() : void
      {
         background = new MWindow_background();
         background.width = 573;
         background.height = 324;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.width = background.width - 12;
         this.background2.height = background.height - 39 - 25;
         this.background2.x = 6;
         this.background2.y = 39;
         addChild(this.background2);
         this.cell0 = new WangBossCell();
         this.cell0.x = 11;
         this.cell0.y = this.background2.y + 5;
         addChild(this.cell0);
         this.cell1 = new WangBossCell();
         this.cell1.x = this.cell0.x + this.cell0.width + 1;
         this.cell1.y = this.background2.y + 5;
         addChild(this.cell1);
         this.cell2 = new WangBossCell();
         this.cell2.x = this.cell1.x + this.cell1.width + 1;
         this.cell2.y = this.background2.y + 5;
         addChild(this.cell2);
         this.cells = [this.cell0,this.cell1,this.cell2];
      }
      
      private function __setPage(param1:PageEvent) : void
      {
         this.requestData(this._pageComponent.indexBegin,this._pageComponent.indexEnd);
      }
      
      private function requestData(param1:int = 0, param2:int = 3) : void
      {
         this.removeData();
         param2 = param2 >= this.data.length ? int(this.data.length) : param2;
         var _loc3_:Array = this.data.slice(param1,param2);
         var _loc4_:int = int(_loc3_.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            this.cells[_loc5_].setData(_loc3_[_loc5_]);
            _loc5_++;
         }
      }
      
      private function setBaseData() : void
      {
         var _loc3_:Object = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"BossWang");
         var _loc2_:int = 0;
         while(_loc2_ < 10000)
         {
            if(!_loc1_.boss.hasOwnProperty(_loc2_ + ""))
            {
               break;
            }
            _loc3_ = _loc1_.boss[_loc2_];
            _loc3_.index = _loc2_;
            this.data.push(_loc3_);
            _loc2_++;
         }
      }
   }
}

